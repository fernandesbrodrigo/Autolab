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

variable "kafka_version" {
  description = "Versão do Apache Kafka para o MSK"
  type        = string
  default     = "2.8.1"
}

variable "kafka_broker_nodes" {
  description = "Número de nós broker para o MSK"
  type        = number
  default     = 2
}

variable "kafka_instance_type" {
  description = "Tipo de instância para os brokers do MSK"
  type        = string
  default     = "kafka.t3.small"
}

variable "kafka_ebs_volume_size" {
  description = "Tamanho do volume EBS para os brokers do MSK (GB)"
  type        = number
  default     = 100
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
  description = "Nome da chave EC2 para acesso SSH ao EMR"
  type        = string
  default     = "your-key-pair-name" # Altere para o nome da sua chave
}

variable "hudi_version" {
  description = "Versão do Apache Hudi a ser instalada no EMR"
  type        = string
  default     = "0.14.0"
}


