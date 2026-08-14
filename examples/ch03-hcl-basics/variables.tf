# 第3章 3.3「variable」
#
# 3.3.1 variableブロックの構文

variable "bucket_name" {
  type        = string
  description = "作成するS3バケットの名前"
}

# 3.3.2 type、default、description
# （このサンプルでは直接使用しないが、書き方の例として掲載）
variable "multi_az" {
  type        = bool
  default     = false
  description = "RDSをMulti-AZ構成にするかどうか"
}
