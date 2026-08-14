# --- 共通 ---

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
  default     = "ap-northeast-1"
  description = "デプロイ先のAWSリージョン"
}

# --- VPC（第5章） ---

variable "vpc_cidr" {
  type        = string
  description = "VPC全体のCIDRブロック"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "パブリックサブネットのCIDRブロック一覧"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "プライベートサブネットのCIDRブロック一覧"
}

variable "availability_zones" {
  type        = list(string)
  description = "サブネットを配置するアベイラビリティゾーン一覧"
}

variable "nat_gateway_count" {
  type        = number
  default     = 1
  description = "NATゲートウェイの数。devは1、本番はAZ数分（13.5.1参照）"
}

# --- ALB（第8章） ---

variable "alb_enable_deletion_protection" {
  type        = bool
  default     = false
  description = "ALBの削除保護。devでは頻繁に作り直すためfalse、本番環境ではtrueにすること"
}

variable "alb_maintenance_mode_enabled" {
  type        = bool
  default     = false
  description = "trueにするとALBが全リクエストにメンテナンス応答(503)を返す"
}

# --- WAF（第9章） ---

variable "waf_general_rate_limit" {
  type        = number
  default     = 2000
  description = "全エンドポイント向けIP単位のレート制限（5分間）"
}

variable "waf_auth_rate_limit" {
  type        = number
  default     = 300
  description = "ログイン・サインアップ系エンドポイント向けIP単位のレート制限（5分間）"
}

# --- ECS Fargate（第6章） ---

variable "app_image_tag" {
  type        = string
  default     = "latest"
  description = "アプリコンテナイメージのタグ"
}

variable "flyway_image_tag" {
  type        = string
  default     = "latest"
  description = "Flywayマイグレーションコンテナイメージのタグ"
}

variable "batch_image_tag" {
  type        = string
  default     = "latest"
  description = "バッチ処理コンテナイメージのタグ"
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

variable "ecs_min_capacity" {
  type        = number
  default     = 2
  description = "Application Auto Scalingの最小タスク数"
}

variable "ecs_max_capacity" {
  type        = number
  default     = 4
  description = "Application Auto Scalingの最大タスク数"
}

variable "batch_schedule_expression" {
  type        = string
  default     = "cron(0 18 * * ? *)"
  description = "バッチオーケストレーターの起動スケジュール（UTC）"
}

# --- RDS（第7章） ---

variable "rds_engine" {
  type        = string
  default     = "postgres"
  description = "RDSエンジン"
}

variable "rds_engine_version" {
  type        = string
  default     = "16.4"
  description = "RDSエンジンバージョン"
}

variable "rds_instance_class" {
  type        = string
  default     = "db.t4g.micro"
  description = "RDSインスタンスクラス"
}

variable "rds_database_name" {
  type        = string
  default     = "appdb"
  description = "初期作成するデータベース名"
}

variable "rds_master_username" {
  type        = string
  default     = "dbadmin"
  description = "RDSマスターユーザー名"
}

variable "rds_multi_az" {
  type        = bool
  default     = false
  description = "Multi-AZ配置を有効にするか。devはfalse、本番はtrueを推奨"
}

# --- CI/CDパイプライン（第10章） ---

variable "github_repository" {
  type        = string
  description = "連携するGitHubリポジトリ（\"owner/repo\"形式）"
}

variable "github_branch" {
  type        = string
  default     = "main"
  description = "Sourceステージが参照するブランチ名"
}

variable "enable_manual_approval" {
  type        = bool
  default     = false
  description = "本番デプロイ前の手動承認ステージを追加するか"
}

# --- 監視・アラート（第14章） ---

variable "alarm_notification_emails" {
  type        = list(string)
  default     = []
  description = "CloudWatchアラーム通知先のメールアドレス一覧（14.9.1参照）"
}

# --- コスト・コンプライアンス（config / budget モジュール） ---

variable "monthly_budget_limit_usd" {
  type        = number
  default     = 100
  description = "AWS Budgetsの月次コスト上限額（USD）"
}

variable "budget_notification_emails" {
  type        = list(string)
  default     = []
  description = "予算超過通知の送信先メールアドレス一覧"
}

variable "config_notification_emails" {
  type        = list(string)
  default     = []
  description = "AWS Configの非準拠検知通知の送信先メールアドレス一覧"
}
