variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "aws_region" {
  type        = string
  description = "WAFメトリクスのRegionディメンションに使うAWSリージョン"
}

variable "notification_emails" {
  type        = list(string)
  default     = []
  description = "アラーム通知先のメールアドレス一覧（14.9.1）。空の場合はSNSトピックのみ作成し、購読者は登録しない"
}

# --- アプリログ ---

variable "app_log_group_name" {
  type        = string
  description = "アプリのECSタスクが出力するCloudWatch LogsのロググループALB"
}

# --- ECS ---

variable "ecs_cluster_name" {
  type        = string
  description = "監視対象ECSクラスタ名"
}

variable "ecs_service_name" {
  type        = string
  description = "監視対象ECSサービス名"
}

# --- ALB ---

variable "alb_arn_suffix" {
  type        = string
  description = "ALBのCloudWatchメトリクスディメンションに使うarn_suffix"
}

variable "alb_target_group_arn_suffix" {
  type        = string
  description = "ターゲットグループのCloudWatchメトリクスディメンションに使うarn_suffix"
}

variable "alb_elb_5xx_threshold" {
  type        = number
  default     = 10
  description = "ALB自身が返す5xx（HTTPCode_ELB_5XX_Count）のアラーム閾値"
}

variable "alb_target_response_time_threshold" {
  type        = number
  default     = 3
  description = "ALB配下アプリの応答時間（秒）のアラーム閾値"
}

variable "alb_rejected_connections_threshold" {
  type        = number
  default     = 1
  description = "ALBのRejectedConnectionCountのアラーム閾値"
}

# --- RDS ---

variable "rds_instance_id" {
  type        = string
  description = "監視対象RDSインスタンス識別子"
}

variable "rds_database_connections_threshold" {
  type        = number
  default     = 80
  description = "RDSのDatabaseConnectionsのアラーム閾値"
}

# --- ElastiCache Redis ---

variable "redis_cluster_id" {
  type        = string
  description = "監視対象ElastiCache RedisのクラスタID"
}

# --- WAF ---

variable "waf_web_acl_metric_name" {
  type        = string
  description = "WebACL全体のCloudWatchメトリクス名（module.waf.web_acl_metric_name）"
}

variable "waf_auth_rate_limit_metric_name" {
  type        = string
  description = "auth-rate-limitルールのCloudWatchメトリクス名（module.waf.auth_rate_limit_metric_name）"
}

variable "waf_blocked_requests_threshold" {
  type        = number
  default     = 1000
  description = "WAF全体のBlockedRequests急増検知の閾値"
}

variable "waf_auth_rate_limit_threshold" {
  type        = number
  default     = 1
  description = "auth-rate-limitルールがブロックした件数の検知閾値。ブルートフォース試行を1件でも検知する"
}
