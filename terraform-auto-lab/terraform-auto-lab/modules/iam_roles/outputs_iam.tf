output "role_arn" {
  description = "O ARN da IAM Role criada"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "O nome da IAM Role criada"
  value       = aws_iam_role.this.name
}

