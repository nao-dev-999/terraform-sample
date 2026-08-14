variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "notification_emails" {
  type        = list(string)
  default     = []
  description = "AWS Configの非準拠検知通知の送信先メールアドレス一覧"
}
