output "pipeline_name" {
  value = aws_codepipeline.app.name
}

output "artifacts_bucket" {
  value = aws_s3_bucket.artifacts.bucket
}

output "batch_pipeline_name" {
  value = aws_codepipeline.batch.name
}

output "codestar_connection_arn" {
  description = "作成後、AWSマネジメントコンソールで手動認可が必要なCodeStar ConnectionsのARN"
  value       = aws_codestarconnections_connection.github.arn
}
