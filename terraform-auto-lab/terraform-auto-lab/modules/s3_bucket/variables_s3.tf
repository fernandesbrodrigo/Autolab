variable "bucket_name" {
  description = "Nome do bucket S3"
  type        = string
}

variable "enable_versioning" {
  description = "Habilitar versionamento no bucket"
  type        = bool
  default     = true
}

variable "enable_encryption" {
  description = "Habilitar criptografia no bucket"
  type        = bool
  default     = true
}

variable "encryption_algorithm" {
  description = "Algoritmo de criptografia (AES256 ou aws:kms)"
  type        = string
  default     = "AES256"
}

variable "kms_key_id" {
  description = "ID da chave KMS (se encryption_algorithm for aws:kms)"
  type        = string
  default     = null
}

variable "block_public_access" {
  description = "Bloquear acesso público ao bucket"
  type        = bool
  default     = true
}

variable "bucket_policy" {
  description = "Política de bucket em formato JSON"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags para aplicar ao bucket S3"
  type        = map(string)
  default     = {}
}

