# --- WAFログ用S3バケット ---
# バケット名は "aws-waf-logs-" プレフィックスが必須（AWS WAFのログ配信要件）

resource "aws_s3_bucket" "waf_logs" {
  bucket = "aws-waf-logs-${var.project}-${var.env}"

  tags = {
    Name = "aws-waf-logs-${var.project}-${var.env}"
  }
}

resource "aws_s3_bucket_public_access_block" "waf_logs" {
  bucket = aws_s3_bucket.waf_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "waf_logs" {
  bucket = aws_s3_bucket.waf_logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "waf_logs" {
  bucket = aws_s3_bucket.waf_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "waf_logs" {
  bucket = aws_s3_bucket.waf_logs.id

  rule {
    id     = "expire-waf-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.waf_log_retention_days
    }

    # versioning有効化に伴い、旧バージョンも同様に整理する
    noncurrent_version_expiration {
      noncurrent_days = var.waf_log_retention_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# --- WebACL本体 ---
# default_actionはallow、マネージドルール・レートベース制限をブラックリスト方式で積み上げる

resource "aws_wafv2_web_acl" "this" {
  name        = "${var.project}-${var.env}-waf"
  description = "Rate limiting and managed rules for ${var.project}-${var.env} ALB"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  # 優先度1：汎用的な脆弱性対策（XSS・ファイルインクルード・悪意あるボット等）
  # SizeRestrictions_BODYのみ、注文作成等の大きいJSON POSTを誤検知しないようcountモードで運用する
  rule {
    name     = "aws-managed-common-rule-set"
    priority = 1

    override_action {
      dynamic "count" {
        for_each = var.managed_rules_count_mode ? [1] : []
        content {}
      }
      dynamic "none" {
        for_each = var.managed_rules_count_mode ? [] : [1]
        content {}
      }
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"

        # POSTボディの大きいJSON(注文作成等)を誤って弾かないよう、サイズ制限ルールのみ
        # カウントモードで運用し、WAFログ/CloudWatchで実際の影響を監視してから判断する。
        rule_action_override {
          name = "SizeRestrictions_BODY"
          action_to_use {
            count {}
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-common-rule-set"
      sampled_requests_enabled   = true
    }
  }

  # 優先度2：公開済み攻撃ツールのシグネチャ等、既知の悪意あるリクエストパターン
  rule {
    name     = "aws-managed-known-bad-inputs"
    priority = 2

    override_action {
      dynamic "count" {
        for_each = var.managed_rules_count_mode ? [1] : []
        content {}
      }
      dynamic "none" {
        for_each = var.managed_rules_count_mode ? [] : [1]
        content {}
      }
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-known-bad-inputs"
      sampled_requests_enabled   = true
    }
  }

  # 優先度3：SQLインジェクション対策（RDBMS + ORM構成に対する典型的な攻撃ベクトル）
  rule {
    name     = "aws-managed-sqli"
    priority = 3

    override_action {
      dynamic "count" {
        for_each = var.managed_rules_count_mode ? [1] : []
        content {}
      }
      dynamic "none" {
        for_each = var.managed_rules_count_mode ? [] : [1]
        content {}
      }
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-sqli"
      sampled_requests_enabled   = true
    }
  }

  # 優先度4：ボットネット・スキャナ等、既知の悪意あるIPのレピュテーションリスト
  rule {
    name     = "aws-managed-ip-reputation"
    priority = 4

    override_action {
      dynamic "count" {
        for_each = var.managed_rules_count_mode ? [1] : []
        content {}
      }
      dynamic "none" {
        for_each = var.managed_rules_count_mode ? [] : [1]
        content {}
      }
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-ip-reputation"
      sampled_requests_enabled   = true
    }
  }

  # 優先度5：ログイン・サインアップ系エンドポイントへのレート制限（ブルートフォース対策）
  rule {
    name     = "auth-rate-limit"
    priority = 5

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.auth_rate_limit
        aggregate_key_type = "IP"

        scope_down_statement {
          or_statement {
            statement {
              byte_match_statement {
                search_string         = "/auth/login"
                positional_constraint = "CONTAINS"
                field_to_match {
                  uri_path {}
                }
                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
            statement {
              byte_match_statement {
                search_string         = "/auth/signup"
                positional_constraint = "CONTAINS"
                field_to_match {
                  uri_path {}
                }
                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-auth-rate-limit"
      sampled_requests_enabled   = true
    }
  }

  # 優先度6：全エンドポイント向けの粗いレート制限（足切り）
  rule {
    name     = "general-rate-limit"
    priority = 6

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.general_rate_limit
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project}-${var.env}-general-rate-limit"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project}-${var.env}-waf"
    sampled_requests_enabled   = true
  }

  tags = {
    Name = "${var.project}-${var.env}-waf"
  }
}

resource "aws_wafv2_web_acl_association" "alb" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}

# --- ログ配信設定：機微情報のマスキング ---
# JWT認証のAuthorizationヘッダー、およびRedisセッションのCookieヘッダーは
# 機密情報を含むため、ログから除外する。

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  resource_arn            = aws_wafv2_web_acl.this.arn
  log_destination_configs = [aws_s3_bucket.waf_logs.arn]

  redacted_fields {
    single_header {
      name = "authorization"
    }
  }

  redacted_fields {
    single_header {
      name = "cookie"
    }
  }
}
