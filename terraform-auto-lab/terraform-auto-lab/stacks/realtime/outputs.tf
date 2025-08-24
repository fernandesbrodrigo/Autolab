output "msk_cluster_arn" {
  description = "O ARN do cluster MSK"
  value       = aws_msk_cluster.kafka.arn
}

output "emr_cluster_id" {
  description = "O ID do cluster EMR"
  value       = aws_emr_cluster.spark.id
}

output "data_lake_bucket_name" {
  description = "O nome do bucket S3 do Data Lake"
  value       = aws_s3_bucket.data_lake.bucket
}

output "glue_hudi_database_name" {
  description = "O nome do banco de dados Glue para Hudi"
  value       = aws_glue_catalog_database.hudi_database.name
}


