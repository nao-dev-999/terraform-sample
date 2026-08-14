variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC全体のCIDRブロック"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "パブリックサブネットのCIDRブロック一覧（availability_zonesと同じ順序・要素数で対応させる）"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "プライベートサブネットのCIDRブロック一覧（availability_zonesと同じ順序・要素数で対応させる）"
}

variable "availability_zones" {
  type        = list(string)
  description = "サブネットを配置するアベイラビリティゾーン一覧"
}

variable "nat_gateway_count" {
  type        = number
  default     = 1
  description = "作成するNATゲートウェイの数。検証環境はコスト優先で1、本番環境はAZ障害時のSPOFを避けるためAZ数分（第5章3.3参照）"
}

variable "vpc_flow_log_retention_days" {
  type        = number
  default     = 90
  description = "VPC Flow LogsをS3に保持する日数（経過後は自動削除）"
}
