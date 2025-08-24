output "mwaa_environment_arn" {
  description = "O ARN do ambiente MWAA"
  value       = aws_mwaa_environment.airflow.arn
}

output "data_lake_bucket_name" {
  description = "O nome do bucket S3 do Data Lake"
  value       = aws_s3_bucket.data_lake.bucket
}

output "emr_cluster_id" {
  description = "O ID do cluster EMR"
  value       = aws_emr_cluster.spark.id
}

output "glue_delta_database_name" {
  description = "O nome do banco de dados Glue para Delta Lake"
  value       = aws_glue_catalog_database.delta_database.name
}

output "docker_terraform_instance_public_ip" {
  description = "O IP público da instância EC2 com Docker e Terraform"
  value       = aws_instance.docker_terraform_runner.public_ip
}


