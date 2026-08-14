output "app_repository_url" {
  value = aws_ecr_repository.this["app"].repository_url
}

output "flyway_repository_url" {
  value = aws_ecr_repository.this["flyway"].repository_url
}

output "batch_repository_url" {
  value = aws_ecr_repository.this["batch"].repository_url
}
