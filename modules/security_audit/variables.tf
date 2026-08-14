variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "config_sns_topic_arn" {
  type        = string
  description = "GuardDutyの検出結果通知に再利用する、module.configで作成済みのSNSトピックARN"
}
