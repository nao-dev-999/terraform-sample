# S3バックエンド（State保存先）。11.2.1参照。
# ロックはS3ネイティブロック（use_lockfile、Terraform 1.11以降）を使用し、
# DynamoDBテーブルを追加で管理しないAfter側の構成を採用している（11.3.3のBefore/After比較参照）。
#
# 従来方式（DynamoDBロック）を使う場合は use_lockfile を外し、
# 事前に作成したDynamoDBテーブルを dynamodb_table で指定する。
terraform {
  backend "s3" {
    bucket       = "terraform-bucket-tf-state"
    key          = "envs/dev/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
    # dynamodb_table = "your-terraform-state-lock"
  }
}
