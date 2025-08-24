output "mwaa_environment_arn" {
  description = "O ARN do ambiente MWAA"
  value       = aws_mwaa_environment.airflow.arn
}

output "rds_postgresql_endpoint" {
  description = "O endpoint do banco de dados PostgreSQL"
  value       = aws_db_instance.postgresql.address
}

output "mq_rabbitmq_endpoint" {
  description = "O endpoint do broker RabbitMQ"
  value       = aws_mq_broker.rabbitmq.instances[0].console_url
}

output "nifi_instance_public_ip" {
  description = "O IP público da instância EC2 do NiFi"
  value       = aws_instance.nifi.public_ip
}


