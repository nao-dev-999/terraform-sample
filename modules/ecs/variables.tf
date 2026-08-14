variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "vpc_id" {
  type        = string
  description = "ECSタスク・Redisを配置するVPCのID"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "ECSタスク・Redisを配置するプライベートサブネットのID一覧"
}

variable "alb_sg_id" {
  type        = string
  description = "ALB用セキュリティグループのID（ECSタスク用SGのingress許可元）"
}

variable "target_group_arn" {
  type        = string
  description = "ECS ServiceがトラフィックをアタッチするALBターゲットグループのARN"
}

variable "app_image_url" {
  type        = string
  description = "アプリコンテナイメージのECRリポジトリURL"
}

variable "app_image_tag" {
  type        = string
  default     = "latest"
  description = "アプリコンテナイメージのタグ"
}

variable "flyway_image_url" {
  type        = string
  description = "Flywayマイグレーションコンテナイメージのリポジトリを含むECRリポジトリURL"
}

variable "flyway_image_tag" {
  type        = string
  default     = "latest"
  description = "Flywayマイグレーションコンテナイメージのタグ"
}

variable "batch_image_url" {
  type        = string
  description = "バッチ処理コンテナイメージのECRリポジトリURL"
}

variable "batch_image_tag" {
  type        = string
  default     = "latest"
  description = "バッチ処理コンテナイメージのタグ"
}

variable "db_host" {
  type        = string
  description = "接続先RDSのエンドポイント（module.rds.rds_endpoint）"
}

variable "db_port" {
  type        = number
  default     = 5432
  description = "接続先RDSのポート"
}

variable "db_password_secret_arn" {
  type        = string
  description = "RDSマスターユーザーのSecrets Manager ARN（username/passwordキーを含む）"
}

variable "task_cpu" {
  type        = string
  default     = "512"
  description = "アプリタスクのCPUユニット"
}

variable "task_memory" {
  type        = string
  default     = "1024"
  description = "アプリタスクのメモリ（MiB）"
}

variable "desired_count" {
  type        = number
  default     = 2
  description = "ECS Serviceの希望タスク数"
}

variable "min_capacity" {
  type        = number
  default     = 1
  description = "Application Auto Scalingの最小タスク数"
}

variable "max_capacity" {
  type        = number
  default     = 4
  description = "Application Auto Scalingの最大タスク数"
}

variable "batch_schedule_expression" {
  type        = string
  default     = "cron(0 18 * * ? *)"
  description = "バッチオーケストレーターを起動するEventBridge Schedulerのスケジュール式（UTC）"
}

variable "redis_node_type" {
  type        = string
  default     = "cache.t4g.micro"
  description = "ElastiCache Redisのノードタイプ"
}
