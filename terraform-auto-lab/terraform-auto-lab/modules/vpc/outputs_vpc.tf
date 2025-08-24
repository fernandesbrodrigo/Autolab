output "vpc_id" {
  description = "O ID da VPC criada"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Os IDs das sub-redes públicas"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Os IDs das sub-redes privadas"
  value       = aws_subnet.private[*].id
}

output "public_route_table_id" {
  description = "O ID da tabela de rotas pública"
  value       = aws_route_table.public.id
}

output "private_route_table_ids" {
  description = "Os IDs das tabelas de rotas privadas"
  value       = aws_route_table.private[*].id
}

