# Stack 2: Orquestração e Pipeline Clássico
# Componentes: Apache NiFi, Apache Airflow (MWAA), PostgreSQL (RDS), RabbitMQ (Amazon MQ)

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Módulo VPC para isolamento da stack
module "vpc" {
  source = "../../modules/vpc"
  
  project_name         = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnets_cidr = var.public_subnets_cidr
  private_subnets_cidr = var.private_subnets_cidr
}

# Security Groups para os componentes
resource "aws_security_group" "nifi" {
  name_prefix = "${var.project_name}-nifi-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr] # Acesso da VPC
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-nifi-sg"
  }
}

resource "aws_security_group" "rds" {
  name_prefix = "${var.project_name}-rds-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 5432 # PostgreSQL default port
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr] # Acesso da VPC
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

resource "aws_security_group" "mq" {
  name_prefix = "${var.project_name}-mq-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 5671 # AMQP/TLS
    to_port     = 5672 # AMQP
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    from_port   = 8161 # Web console
    to_port     = 8162 # Web console TLS
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-mq-sg"
  }
}

# IAM Role para MWAA
resource "aws_iam_role" "mwaa_execution_role" {
  name = "${var.project_name}-mwaa-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "airflow.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "mwaa_execution_role_policy" {
  role       = aws_iam_role.mwaa_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonMWAAFullAccess"
}

resource "aws_iam_role_policy" "mwaa_s3_policy" {
  name = "${var.project_name}-mwaa-s3-policy"
  role = aws_iam_role.mwaa_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetBucketLocation",
          "s3:ListBucket",
          "s3:ListAllMyBuckets",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts",
          "s3:GetBucketAcl"
        ]
        Resource = [
          aws_s3_bucket.mwaa_dags.arn,
          "${aws_s3_bucket.mwaa_dags.arn}/*"
        ]
      }
    ]
  })
}

# S3 Bucket para DAGs do MWAA
resource "aws_s3_bucket" "mwaa_dags" {
  bucket = "${var.project_name}-mwaa-dags-${random_string.bucket_suffix.result}"

  tags = {
    Name = "${var.project_name}-mwaa-dags"
  }
}

resource "aws_s3_bucket_versioning" "mwaa_dags" {
  bucket = aws_s3_bucket.mwaa_dags.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "mwaa_dags" {
  bucket = aws_s3_bucket.mwaa_dags.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# MWAA Environment (Airflow)
resource "aws_mwaa_environment" "airflow" {
  name                = "${var.project_name}-airflow"
  execution_role_arn  = aws_iam_role.mwaa_execution_role.arn
  source_bucket_arn   = aws_s3_bucket.mwaa_dags.arn
  webserver_access_mode = "PRIVATE_ONLY"
  
  network_configuration {
    subnet_ids         = module.vpc.private_subnet_ids
    security_group_ids = [aws_security_group.mwaa_sg.id]
  }

  tags = {
    Name = "${var.project_name}-airflow"
  }
}

resource "aws_security_group" "mwaa_sg" {
  name_prefix = "${var.project_name}-mwaa-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-mwaa-sg"
  }
}

# RDS Instance (PostgreSQL)
resource "aws_db_subnet_group" "rds" {
  name       = "${var.project_name}-rds-subnet-group"
  subnet_ids = module.vpc.private_subnet_ids

  tags = {
    Name = "${var.project_name}-rds-subnet-group"
  }
}

resource "aws_db_instance" "postgresql" {
  allocated_storage    = var.rds_allocated_storage
  engine               = "postgres"
  engine_version       = var.rds_engine_version
  instance_class       = var.rds_instance_class
  db_name              = var.rds_db_name
  username             = var.rds_username
  password             = var.rds_password
  parameter_group_name = "default.postgres${split(".", var.rds_engine_version)[0]}"
  skip_final_snapshot  = true
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name = aws_db_subnet_group.rds.name

  tags = {
    Name = "${var.project_name}-postgresql"
  }
}

# Amazon MQ Broker (RabbitMQ)
resource "aws_mq_broker" "rabbitmq" {
  broker_name        = "${var.project_name}-rabbitmq"
  engine_type        = "RabbitMQ"
  engine_version     = var.mq_engine_version
  host_instance_type = var.mq_instance_type
  deployment_mode    = "SINGLE_INSTANCE"
  subnet_ids         = [module.vpc.private_subnet_ids[0]] # RabbitMQ single instance only uses one subnet
  security_groups    = [aws_security_group.mq.id]
  
  user {
    username = var.mq_username
    password = var.mq_password
  }

  tags = {
    Name = "${var.project_name}-rabbitmq"
  }
}

# EC2 Instance para NiFi
resource "aws_instance" "nifi" {
  ami           = var.nifi_ami_id
  instance_type = var.nifi_instance_type
  subnet_id     = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.nifi.id]
  key_name      = var.ec2_key_name

  user_data = templatefile("${path.module}/scripts/nifi_install.sh", {})

  tags = {
    Name = "${var.project_name}-nifi"
  }
}


