variable "name" {
  description = "Nome da IAM Role"
  type        = string
}

variable "assume_role_policy" {
  description = "Política de assume role em formato JSON"
  type        = string
}

variable "policy_arns" {
  description = "Lista de ARNs de políticas AWS gerenciadas para anexar à role"
  type        = list(string)
  default     = []
}

variable "create_inline_policy" {
  description = "Se deve criar uma política inline para a role"
  type        = bool
  default     = false
}

variable "inline_policy" {
  description = "Política inline em formato JSON (obrigatória se create_inline_policy for true)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags para aplicar à IAM Role"
  type        = map(string)
  default     = {}
}

