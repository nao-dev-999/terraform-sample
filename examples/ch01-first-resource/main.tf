# 第1章 1.3.4「実際のTerraformコードを1つだけ見てみる」
#
# S3バケットを1つ作成するだけの、最も簡単な例。
# 実行するときは以下の3つのコマンドを使う。
#
#   $ terraform init
#   $ terraform plan
#   $ terraform apply

resource "aws_s3_bucket" "example" {
  bucket = "example-bucket"
}
