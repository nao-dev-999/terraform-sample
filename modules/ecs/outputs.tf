output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "service_name" {
  value = aws_ecs_service.app.name
}

output "ecs_sg_id" {
  value = aws_security_group.ecs.id
}

output "task_execution_role_arn" {
  value = aws_iam_role.task_execution.arn
}

output "task_role_arn" {
  value = aws_iam_role.task.arn
}

output "flyway_task_definition_family" {
  value = aws_ecs_task_definition.flyway.family
}

output "batch_task_definition_family" {
  value = aws_ecs_task_definition.batch.family
}

output "redis_host" {
  description = "ElastiCache Redisエンドポイント"
  value       = aws_elasticache_cluster.this.cache_nodes[0].address
}

output "redis_cluster_id" {
  description = "ElastiCache RedisのクラスタID（CloudWatchメトリクスのCacheClusterIdディメンションに使用）"
  value       = aws_elasticache_cluster.this.cluster_id
}

output "app_log_group_name" {
  description = "アプリコンテナが出力するCloudWatch Logsのロググループ名"
  value       = aws_cloudwatch_log_group.app.name
}

output "batch_orchestrator_arn" {
  value = aws_sfn_state_machine.batch_orchestrator.arn
}
