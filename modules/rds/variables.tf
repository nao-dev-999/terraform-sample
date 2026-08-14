variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "identifier" {
  type        = string
  description = "DBインスタンス識別子"
}

variable "engine" {
  type        = string
  default     = "postgres"
  description = "データベースエンジン"
}

variable "engine_version" {
  type        = string
  default     = "16.4"
  description = "データベースエンジンのバージョン"
}

variable "instance_class" {
  type        = string
  default     = "db.t4g.micro"
  description = "DBインスタンスクラス。devはコスト優先の小さめクラス、本番は性能要件に合わせて変更する"
}

variable "max_allocated_storage" {
  type        = number
  default     = 100
  description = "ストレージオートスケーリングの上限（GiB）"
}

variable "database_name" {
  type        = string
  description = "初期作成するデータベース名"
}

variable "master_username" {
  type        = string
  default     = "dbadmin"
  description = "マスターユーザー名"
}

variable "vpc_id" {
  type        = string
  description = "RDSとセキュリティグループを配置するVPCのID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "DB Subnet Groupに含めるプライベートサブネットのID一覧"
}

variable "rds_egress_cidr_blocks" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "RDS用セキュリティグループの外向き通信の許可先。検証環境は最小構成として全許可、本番想定では[]にして必要な宛先のみ個別許可する（7.2.3のBefore/After参照）"
}

variable "multi_az" {
  type        = bool
  default     = false
  description = "Multi-AZ配置を有効にするか。検証環境はコスト優先でfalse、本番環境は可用性のためtrueを推奨"
}

variable "backup_retention_period" {
  type        = number
  default     = 7
  description = "自動バックアップの保持日数"
}

variable "skip_final_snapshot" {
  type        = bool
  default     = true
  description = "destroy時に最終スナップショットの取得をスキップするか。検証環境はtrue、本番環境はfalseにすること"
}

variable "deletion_protection" {
  type        = bool
  default     = false
  description = "RDSインスタンスの削除保護。検証環境はfalse、本番環境はtrueにすること"
}

variable "max_connections_threshold" {
  type        = number
  default     = 80
  description = "DatabaseConnectionsアラームの閾値"
}

variable "alarm_sns_topic_arn" {
  type        = string
  default     = null
  description = "RDS関連のCloudWatchアラーム・イベント通知先のSNSトピックARN"
}

variable "enable_secret_rotation" {
  type        = bool
  default     = false
  description = "trueの場合、AWS提供のSAR（Serverless Application Repository）ローテーションLambdaと連携してマスターパスワードを自動ローテーションする。事前にLambdaのデプロイが必要（7.3.3参照）。"
}

variable "rotation_lambda_arn" {
  type        = string
  default     = null
  description = "enable_secret_rotation=trueの場合に指定する、SARローテーションLambdaのARN"
}
