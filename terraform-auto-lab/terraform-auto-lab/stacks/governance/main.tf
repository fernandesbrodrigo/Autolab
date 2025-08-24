# Stack 3: Data Governance e Qualidade de Dados
# Componentes: Apache Airflow (MWAA), Delta Lake (S3 + Glue + EMR/Spark), Apache Spark (EMR), Docker + Terraform (EC2)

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
resource "aws_security_group" "emr" {
  name_prefix = "${var.project_name}-emr-governance-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    from_port   = 8088
    to_port     = 8088
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    from_port   = 4040
    to_port     = 4040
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
    Name = "${var.project_name}-emr-governance-sg"
  }
}

resource "aws_security_group" "mwaa_sg" {
  name_prefix = "${var.project_name}-mwaa-governance-"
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
    Name = "${var.project_name}-mwaa-governance-sg"
  }
}

resource "aws_security_group" "docker_terraform_ec2" {
  name_prefix = "${var.project_name}-docker-tf-ec2-"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr] # Acesso SSH
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-docker-tf-ec2-sg"
  }
}

# IAM Role para MWAA
resource "aws_iam_role" "mwaa_execution_role" {
  name = "${var.project_name}-mwaa-governance-execution-role"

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
  name = "${var.project_name}-mwaa-governance-s3-policy"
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
  bucket = "${var.project_name}-mwaa-governance-dags-${random_string.bucket_suffix.result}"

  tags = {
    Name = "${var.project_name}-mwaa-governance-dags"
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
  name                = "${var.project_name}-governance-airflow"
  execution_role_arn  = aws_iam_role.mwaa_execution_role.arn
  source_bucket_arn   = aws_s3_bucket.mwaa_dags.arn
  webserver_access_mode = "PRIVATE_ONLY"
  
  network_configuration {
    subnet_ids         = module.vpc.private_subnet_ids
    security_group_ids = [aws_security_group.mwaa_sg.id]
  }

  tags = {
    Name = "${var.project_name}-governance-airflow"
  }
}

# S3 Bucket para Data Lake (Delta Lake)
resource "aws_s3_bucket" "data_lake" {
  bucket = "${var.project_name}-governance-data-lake-${random_string.bucket_suffix.result}"

  tags = {
    Name = "${var.project_name}-governance-data-lake"
  }
}

resource "aws_s3_bucket_versioning" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# IAM Role para EMR
resource "aws_iam_role" "emr_service_role" {
  name = "${var.project_name}-emr-governance-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "elasticmapreduce.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "emr_service_role" {
  role       = aws_iam_role.emr_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonElasticMapReduceRole"
}

resource "aws_iam_role" "emr_instance_profile" {
  name = "${var.project_name}-emr-governance-instance-profile"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "emr_instance_profile" {
  role       = aws_iam_role.emr_instance_profile.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonElasticMapReduceforEC2Role"
}

resource "aws_iam_instance_profile" "emr_instance_profile" {
  name = "${var.project_name}-emr-governance-instance-profile"
  role = aws_iam_role.emr_instance_profile.name
}

# EMR Cluster (Spark para Delta Lake)
resource "aws_emr_cluster" "spark" {
  name          = "${var.project_name}-governance-spark"
  release_label = var.emr_release_label
  applications  = ["Spark", "Hadoop", "Hive", "Livy"]

  ec2_attributes {
    subnet_id                         = module.vpc.private_subnet_ids[0]
    emr_managed_master_security_group = aws_security_group.emr.id
    emr_managed_slave_security_group  = aws_security_group.emr.id
    instance_profile                  = aws_iam_instance_profile.emr_instance_profile.arn
    key_name                         = var.ec2_key_name
  }

  master_instance_group {
    instance_type = var.emr_master_instance_type
  }

  core_instance_group {
    instance_type  = var.emr_core_instance_type
    instance_count = var.emr_core_instance_count

    ebs_config {
      size                 = var.emr_ebs_volume_size
      type                 = "gp3"
      volumes_per_instance = 1
    }
  }

  configurations_json = jsonencode([
    {
      "Classification" : "spark-defaults",
      "Properties" : {
        "spark.sql.extensions" : "io.delta.sql.DeltaSparkSessionExtension",
        "spark.sql.catalog.spark_catalog" : "org.apache.spark.sql.delta.catalog.DeltaCatalog"
      }
    }
  ])

  bootstrap_action {
    path = "s3://${aws_s3_bucket.emr_bootstrap.bucket}/bootstrap.sh"
    name = "Install Delta Lake"
  }

  service_role = aws_iam_role.emr_service_role.arn

  tags = {
    Name = "${var.project_name}-governance-spark"
  }

  depends_on = [aws_s3_object.bootstrap_script]
}

# S3 Bucket para scripts de bootstrap do EMR
resource "aws_s3_bucket" "emr_bootstrap" {
  bucket = "${var.project_name}-emr-governance-bootstrap-${random_string.bucket_suffix.result}"

  tags = {
    Name = "${var.project_name}-emr-governance-bootstrap"
  }
}

resource "aws_s3_object" "bootstrap_script" {
  bucket = aws_s3_bucket.emr_bootstrap.bucket
  key    = "bootstrap.sh"
  content = templatefile("${path.module}/scripts/bootstrap.sh", {
    delta_lake_version = var.delta_lake_version
  })
}

# AWS Glue Data Catalog para Delta Lake
resource "aws_glue_catalog_database" "delta_database" {
  name = "${var.project_name}_delta_database"
}

resource "aws_glue_crawler" "delta_crawler" {
  database_name = aws_glue_catalog_database.delta_database.name
  name          = "${var.project_name}-delta-crawler"
  role          = aws_iam_role.glue_crawler.arn

  s3_target {
    path = "s3://${aws_s3_bucket.data_lake.bucket}/delta/"
  }

  configuration = jsonencode({
    Grouping = {
      TableGroupingPolicy = "CombineCompatibleSchemas"
    }
    CrawlerOutput = {
      Partitions = {
        AddOrUpdateBehavior = "InheritFromTable"
      }
    }
    Version = 1.0
  })
}

resource "aws_iam_role" "glue_crawler" {
  name = "${var.project_name}-glue-governance-crawler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_crawler" {
  role       = aws_iam_role.glue_crawler.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy" "glue_crawler_s3" {
  name = "${var.project_name}-glue-governance-crawler-s3-policy"
  role = aws_iam_role.glue_crawler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.data_lake.arn,
          "${aws_s3_bucket.data_lake.arn}/*"
        ]
      }
    ]
  })
}

# EC2 Instance para Docker e Terraform
resource "aws_instance" "docker_terraform_runner" {
  ami           = var.docker_terraform_ami_id
  instance_type = var.docker_terraform_instance_type
  subnet_id     = module.vpc.private_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.docker_terraform_ec2.id]
  key_name      = var.ec2_key_name

  user_data = templatefile("${path.module}/scripts/docker_terraform_install.sh", {})

  tags = {
    Name = "${var.project_name}-docker-terraform-runner"
  }
}


