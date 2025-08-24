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

variable "emr_release_label" {
  description = "Release Label do EMR"
  type        = string
  default     = "emr-6.15.0"
}

variable "emr_master_instance_type" {
  description = "Tipo de instância para o nó master do EMR"
  type        = string
  default     = "m5.xlarge"
}

variable "emr_core_instance_type" {
  description = "Tipo de instância para os nós core do EMR"
  type        = string
  default     = "m5.xlarge"
}

variable "emr_core_instance_count" {
  description = "Número de nós core para o EMR"
  type        = number
  default     = 2
}

variable "emr_ebs_volume_size" {
  description = "Tamanho do volume EBS para os nós core do EMR (GB)"
  type        = number
  default     = 50
}

variable "ec2_key_name" {
  description = "Nome da chave EC2 para acesso SSH ao EMR e Docker/Terraform EC2"
  type        = string
  default     = "your-key-pair-name" # Altere para o nome da sua chave
}

variable "delta_lake_version" {
  description = "Versão do Delta Lake a ser instalada no EMR"
  type        = string
  default     = "2.4.0"
}

variable "docker_terraform_ami_id" {
  description = "AMI ID para a instância EC2 com Docker e Terraform"
  type        = string
  default     = "ami-0abcdef1234567890" # Substitua por uma AMI Linux 2 ou Ubuntu
}

variable "docker_terraform_instance_type" {
  description = "Tipo de instância para a EC2 com Docker e Terraform"
  type        = string
  default     = "t3.medium"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block permitido para acesso SSH à instância EC2 com Docker/Terraform"
  type        = string
  default     = "0.0.0.0/0" # ATENÇÃO: Mude para seu IP ou CIDR específico em produção
}


