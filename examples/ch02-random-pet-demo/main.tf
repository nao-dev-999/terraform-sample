# 第2章 2.5.1「最小構成でplan/apply/destroyを試す」
#
# AWSアカウントが無くても動作確認できる、random_petリソースを使った最小構成。
#
# 実行手順:
#   $ terraform init
#   $ terraform plan    # 何が作成されるかを事前に確認する
#   $ terraform apply   # 実際に作成する（確認プロンプトで yes を入力）
#   $ terraform destroy # 作成したリソースを削除する（確認プロンプトで yes を入力）

terraform {
  required_version = "~> 1.9"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

resource "random_pet" "this" {
  length = 2
}

output "pet_name" {
  value = random_pet.this.id
}
