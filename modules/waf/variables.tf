variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "alb_arn" {
  type        = string
  description = "WebACLを関連付けるALBのARN"
}

variable "waf_log_retention_days" {
  type        = number
  default     = 30
  description = "WAFログをS3に保持する日数（経過後は自動削除）"
}

variable "managed_rules_count_mode" {
  type        = bool
  default     = false
  description = "trueにするとマネージドルールグループ全体をカウントモード（ブロックせず記録のみ）に切り替える。新しいルールセット導入時の影響調査に使う。"
}

variable "general_rate_limit" {
  type        = number
  default     = 2000
  description = "IPアドレス単位のリクエスト上限（5分間のローリングウィンドウ、AWS WAFv2の最小値は100）。全エンドポイント向けの粗い足切り。細かい制限はアプリ側のFilterで行う。"
}

variable "auth_rate_limit" {
  type        = number
  default     = 300
  description = "ログイン・サインアップ系エンドポイント（/auth/login, /auth/signup を含むパス）向けのIP単位リクエスト上限（5分間）。ブルートフォース・スパムアカウント作成対策。"
}
