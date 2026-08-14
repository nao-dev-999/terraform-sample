# 第2章 2.2〜2.4「環境構築」
#
# ディレクトリ構成（2.4.1）:
#   getting-started/
#   ├── main.tf       # providerとterraformブロック（このファイル）
#   ├── variables.tf  # 変数定義（第3章で扱う）
#   └── outputs.tf    # 出力定義（第3章で扱う）
#
# 実行手順:
#   $ terraform init
#   $ terraform plan
#   $ terraform apply
#   $ terraform destroy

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
