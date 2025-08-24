variable "project_name" {
  description = "Nome do projeto para tags e nomenclatura de recursos"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block para a VPC"
  type        = string
}

variable "public_subnets_cidr" {
  description = "Lista de CIDR blocks para as sub-redes públicas"
  type        = list(string)
}

variable "private_subnets_cidr" {
  description = "Lista de CIDR blocks para as sub-redes privadas"
  type        = list(string)
}

variable "nifi_ami_id" {
  description = "AMI ID para a instância EC2 do NiFi"
  type        = string
  default     = "ami-0abcdef1234567890" # Substitua por uma AMI Linux 2 ou Ubuntu
}

variable "nifi_instance_type" {
  description = "Tipo de instância para o NiFi"
  type        = string
  default     = "t3.medium"
}

variable "ec2_key_name" {
  description = "Nome da chave EC2 para acesso SSH"
  type        = string
  default     = "your-key-pair-name" # Altere para o nome da sua chave
}

variable "rds_allocated_storage" {
  description = "Tamanho do armazenamento para o RDS PostgreSQL (GB)"
  type        = number
  default     = 20
}

variable "rds_engine_version" {
  description = "Versão do motor PostgreSQL para o RDS"
  type        = string
  default     = "14.7"
}

variable "rds_instance_class" {
  description = "Classe da instância para o RDS PostgreSQL"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_db_name" {
  description = "Nome do banco de dados PostgreSQL"
  type        = string
  default     = "airflow_db"
}

variable "rds_username" {
  description = "Nome de usuário para o banco de dados PostgreSQL"
  type        = string
  default     = "airflow"
}

variable "rds_password" {
  description = "Senha para o banco de dados PostgreSQL"
  type        = string
  sensitive   = true
}

variable "mq_engine_version" {
  description = "Versão do motor RabbitMQ para o Amazon MQ"
  type        = string
  default     = "3.10.20"
}

variable "mq_instance_type" {
  description = "Tipo de instância para o Amazon MQ"
  type        = string
  default     = "mq.t3.micro"
}

variable "mq_username" {
  description = "Nome de usuário para o RabbitMQ"
  type        = string
  default     = "guest"
}

variable "mq_password" {
  description = "Senha para o RabbitMQ"
  type        = string
  sensitive   = true
}


