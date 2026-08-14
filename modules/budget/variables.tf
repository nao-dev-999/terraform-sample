variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "monthly_limit_usd" {
  type        = number
  default     = 100
  description = "AWS Budgetsの月次コスト上限額（USD）。7.12「RDSのコスト」で解説した考え方を、プロジェクト全体のコスト監視として独立モジュール化したもの"
}

variable "notification_emails" {
  type        = list(string)
  default     = []
  description = "予算80%・100%到達時の通知先メールアドレス一覧。空の場合は予算のみ作成し、通知は行わない"
}
