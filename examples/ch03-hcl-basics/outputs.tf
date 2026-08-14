# 第3章 3.4「output」

# 3.4.1 outputブロックの構文
output "bucket_arn" {
  value       = aws_s3_bucket.example.arn
  description = "作成したS3バケットのARN"
}

# 3.5.1 dataブロックの参照結果をoutputで確認する
output "default_vpc_id" {
  value = data.aws_vpc.default.id
}

# 3.5.2 既存リソースを参照する
output "account_id" {
  value = data.aws_caller_identity.current.account_id
}
