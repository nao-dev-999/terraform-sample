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
  description = "ALBとセキュリティグループを配置するVPCのID"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "ALBを配置するパブリックサブネットのID一覧"
}

variable "target_port" {
  type        = number
  default     = 8080
  description = "ターゲットグループがトラフィックを転送するコンテナのポート"
}

variable "health_check_path" {
  type        = string
  default     = "/actuator/health"
  description = "ターゲットグループのヘルスチェックパス"
}

variable "enable_deletion_protection" {
  type        = bool
  default     = false
  description = "ALBの削除保護。誤ってterraform destroy/applyでALBを消してしまうことを防ぐ。devでは頻繁に作り直すためfalse、本番環境ではtrueにすること。"
}

variable "deregistration_delay" {
  type        = number
  default     = 30
  description = "ターゲット登録解除までの待機秒数（デフォルトは300秒）。ECS Fargateのローリングデプロイを速くするため短縮。ECSタスク定義のstopTimeout・アプリのグレースフルシャットダウン時間との整合を取ること。"
}

variable "idle_timeout" {
  type        = number
  default     = 60
  description = "ALBのアイドルタイムアウト秒数。アプリ側のkeepaliveタイムアウトはこの値より長く設定すること。"
}

variable "enable_waf_fail_open" {
  type        = bool
  default     = false
  description = "WAFが応答不能な場合の挙動。false(fail closed)はセキュリティ優先でリクエストを拒否、trueは可用性優先でWAF未検査のままリクエストを通す。"
}

variable "access_log_expiration_days" {
  type        = number
  default     = 90
  description = "ALBアクセスログをS3に保持する日数（経過後は自動削除）"
}

variable "maintenance_mode_enabled" {
  type        = bool
  default     = false
  description = "trueにするとHTTPSリスナーが全リクエストに503のメンテナンス応答を返す"
}

variable "alarm_sns_topic_arns" {
  type        = list(string)
  default     = []
  description = "ALB関連のCloudWatchアラーム通知先のSNSトピックARN一覧"
}
