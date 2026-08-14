# AWS Config（非準拠状態の検知）。vpc・ecr・budgetと同様に他モジュールの出力を必要としない
# 「起点」モジュール（12.1.2参照）。security_auditモジュールはここで作るSNSトピックを
# CloudTrail/GuardDutyの通知先として再利用する。

resource "aws_sns_topic" "config" {
  name = "${var.project}-${var.env}-config-notifications"
}

resource "aws_sns_topic_subscription" "config_email" {
  for_each = toset(var.notification_emails)

  topic_arn = aws_sns_topic.config.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_s3_bucket" "config" {
  bucket        = "${var.project}-${var.env}-config-recordings"
  force_destroy = true

  tags = {
    Name = "${var.project}-${var.env}-config-recordings"
  }
}

resource "aws_s3_bucket_public_access_block" "config" {
  bucket = aws_s3_bucket.config.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "config" {
  bucket = aws_s3_bucket.config.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_role" "config" {
  name = "${var.project}-${var.env}-config-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "config.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "config_managed" {
  role       = aws_iam_role.config.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

resource "aws_iam_role_policy" "config_s3" {
  name = "config-s3-delivery"
  role = aws_iam_role.config.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetBucketAcl"]
      Resource = [aws_s3_bucket.config.arn, "${aws_s3_bucket.config.arn}/*"]
    }]
  })
}

resource "aws_config_configuration_recorder" "this" {
  name     = "${var.project}-${var.env}-recorder"
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "this" {
  name           = "${var.project}-${var.env}-delivery-channel"
  s3_bucket_name = aws_s3_bucket.config.bucket

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_configuration_recorder_status" "this" {
  name       = aws_config_configuration_recorder.this.name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.this]
}

# 本書のインフラ設計方針（VPC/RDS/ALBの各章）と対応する、代表的なマネージドルール
resource "aws_config_config_rule" "s3_bucket_public_read_prohibited" {
  name = "${var.project}-${var.env}-s3-bucket-public-read-prohibited"

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "rds_storage_encrypted" {
  name = "${var.project}-${var.env}-rds-storage-encrypted"

  source {
    owner             = "AWS"
    source_identifier = "RDS_STORAGE_ENCRYPTED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_config_rule" "restricted_ssh" {
  name = "${var.project}-${var.env}-restricted-ssh"

  source {
    owner             = "AWS"
    source_identifier = "INCOMING_SSH_DISABLED"
  }

  depends_on = [aws_config_configuration_recorder.this]
}
