output "vpc_id" {
  value = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "ALB DNS名（ブラウザでアクセスするURL）"
  value       = module.alb.alb_dns_name
}

output "ecr_app_repository_url" {
  description = "アプリのECRリポジトリURL"
  value       = module.ecr.app_repository_url
}

output "rds_endpoint" {
  value = module.rds.rds_endpoint
}

output "redis_host" {
  description = "ElastiCache Redisエンドポイント"
  value       = module.ecs.redis_host
}

output "pipeline_name" {
  value = module.codepipeline.pipeline_name
}

output "codestar_connection_arn" {
  description = "作成後、AWSマネジメントコンソールで手動認可が必要なCodeStar ConnectionsのARN(10.4.2参照)"
  value       = module.codepipeline.codestar_connection_arn
}

output "dashboard_name" {
  value = module.alarms.dashboard_name
}

output "cloudtrail_arn" {
  value = module.security_audit.cloudtrail_arn
}
