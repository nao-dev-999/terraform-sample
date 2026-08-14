variable "project" {
  type        = string
  description = "プロジェクト名。リポジトリ名のプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "image_retention_count" {
  type        = number
  default     = 10
  description = "各リポジトリに保持するイメージ数の上限（超過分は古いものから自動削除）"
}
