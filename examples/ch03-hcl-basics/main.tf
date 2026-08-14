# 第3章「HCL文法の基本」
#
# resource・variable・output・dataという4つの基本要素を、1つのサンプルにまとめたもの。

terraform {
  required_version = "~> 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-1"
}

# 3.2.1 resourceブロックの構文
#
#   resource "<リソースタイプ>" "<リソース名>" {
#     <引数1> = <値1>
#     <引数2> = <値2>
#   }

# 3.3.1 variableブロックの構文を使い、バケット名を外部から注入できるようにする
resource "aws_s3_bucket" "example" {
  bucket = var.bucket_name
}

# 3.5.1 dataブロックの構文：デフォルトVPCを参照する
data "aws_vpc" "default" {
  default = true
}

# 3.5.2 既存リソースを参照する：現在のAWSアカウントIDを取得する
data "aws_caller_identity" "current" {}

# 3.6.1 参照（interpolation）
# 本書では ${ } を省略した書き方を基本スタイルとする
# 例: name = "${var.project}-${var.env}-alb-sg" のように複数の値を連結する場合を除き、
#     単純な参照であれば `var.xxx` とだけ書く。
