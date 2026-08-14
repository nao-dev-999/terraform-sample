# 第4章「State管理の基礎」
#
# このディレクトリはコード自体より、Stateを操作するコマンドの練習用です。
# ch01-first-resource を apply したあとに、以下を試してみてください。
#
# 4.3.1 terraform state list / show
#   $ terraform state list
#   aws_s3_bucket.example
#
#   $ terraform state show aws_s3_bucket.example
#
# 4.3.2 terraform import
#   既存のS3バケットをTerraform管理下に置きたい場合は、
#   コード側に空のresourceブロックを用意しておいてからimportする。

resource "aws_s3_bucket" "example" {}

# $ terraform import aws_s3_bucket.example my-existing-bucket-name
