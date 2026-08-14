# --- DB Subnet Group ---

resource "aws_db_subnet_group" "this" {
  name        = "${var.project}-${var.env}-rds-subnet-group"
  subnet_ids  = var.subnet_ids
  description = "RDS subnet group for ${var.project} ${var.env}"

  tags = {
    Name = "${var.project}-${var.env}-rds-subnet-group"
  }
}

# --- セキュリティグループ ---
# egressは検証環境では全許可（最小構成）、本番想定ではrds_egress_cidr_blocks=[]にして
# 実質遮断する（7.2.3のBefore/After参照）。
#
# ECSタスクからの5432番ingressは、あえてこのモジュールのインラインingressブロックには
# 含めていない。module.rds（db_hostをmodule.ecsへ渡す）とmodule.ecs（ecs_sg_idをvar経由で
# module.rdsへ渡す）を互いに参照させると、ALBとECSの関係（12.5.1/12.5.2参照）と全く同じ
# 循環モジュール参照になってしまうため、このルールはenv層で
# aws_vpc_security_group_ingress_rule として両モジュールのSG IDを参照する形で定義する。
resource "aws_security_group" "rds" {
  name        = "${var.project}-${var.env}-rds-sg"
  description = "Security group for rds"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = var.rds_egress_cidr_blocks
    # 必要な場合のみ、拡張機能の取得先などを個別に許可する
  }

  tags = {
    Name = "${var.project}-${var.env}-rds-sg"
  }
}

# --- パラメータグループ ---
# スロークエリログ・監査ログ(pgaudit)を作り込む

resource "aws_db_parameter_group" "this" {
  name   = "${var.project}-${var.env}-pg-params"
  family = "postgres16" # engineのメジャーバージョンに合わせて指定する

  # スロークエリログ: 指定ミリ秒以上かかったクエリを記録する
  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }

  # 監査ログ: pgaudit拡張をプリロードする(static。再起動が必要)
  parameter {
    name         = "shared_preload_libraries"
    value        = "pgaudit"
    apply_method = "pending-reboot"
  }

  # 監査対象: DDL(スキーマ変更)とWRITE(更新系)を記録する
  parameter {
    name  = "pgaudit.log"
    value = "ddl,write"
  }
}

# --- DBインスタンス ---

resource "aws_db_instance" "this" {
  identifier             = var.identifier
  engine                 = var.engine
  engine_version         = var.engine_version
  instance_class         = var.instance_class
  allocated_storage      = 20
  max_allocated_storage  = var.max_allocated_storage
  storage_type           = "gp3"
  db_name                = var.database_name
  username                = var.master_username
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  parameter_group_name    = aws_db_parameter_group.this.name
  publicly_accessible     = false
  port                    = 5432

  # AWSがランダムなパスワードを生成し、Secrets Managerで自動管理する（7.3.3参照）
  manage_master_user_password = true

  # 可用性（7.4）
  multi_az = var.multi_az # 検証環境: false / 本番環境: true

  # バックアップ（7.5）
  backup_retention_period = var.backup_retention_period # 例: 7（7日分保持）
  backup_window            = "17:00-17:30"                # UTC。JSTでは深夜2:00-2:30
  copy_tags_to_snapshot     = true

  skip_final_snapshot       = var.skip_final_snapshot        # 検証: true / 本番: false
  final_snapshot_identifier = "${var.identifier}-final-snapshot"
  deletion_protection        = var.deletion_protection         # 検証: false / 本番: true

  # 性能・監視（7.6, 7.7）
  performance_insights_enabled          = true
  performance_insights_retention_period = 7 # 無料枠は7日

  # メンテナンス（7.8）
  maintenance_window          = "sun:18:00-sun:19:00" # UTC。JSTでは月曜3:00-4:00
  auto_minor_version_upgrade  = false

  lifecycle {
    ignore_changes = [
      engine_version, # auto_minor_version_upgradeによる自動更新の差分を無視
      password,       # Secrets Managerのローテーションによる差分を無視
    ]
  }

  tags = {
    Name = var.identifier
  }
}

# --- マスターパスワードのローテーション（任意。事前にSARローテーションLambdaのデプロイが必要） ---

resource "aws_secretsmanager_secret_rotation" "rds_master" {
  count = var.enable_secret_rotation ? 1 : 0

  secret_id           = aws_db_instance.this.master_user_secret[0].secret_arn
  rotation_lambda_arn = var.rotation_lambda_arn

  rotation_rules {
    automatically_after_days = 90
  }
}

# --- CloudWatchアラーム ---

resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  alarm_name          = "${var.project}-${var.env}-rds-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "RDS CPU使用率が80%を3回連続で超過"
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this.id
  }
  alarm_actions = compact([var.alarm_sns_topic_arn])
}

resource "aws_cloudwatch_metric_alarm" "rds_free_storage" {
  alarm_name          = "${var.project}-${var.env}-rds-storage-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 2147483648 # 2GiB
  alarm_description   = "RDS空きストレージが2GiBを下回った"
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this.id
  }
  alarm_actions = compact([var.alarm_sns_topic_arn])
}

resource "aws_cloudwatch_metric_alarm" "rds_connections" {
  alarm_name          = "${var.project}-${var.env}-rds-connections-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = var.max_connections_threshold
  alarm_description   = "RDS接続数が閾値を超過。コネクションリークやスケールアウトの過多を疑う"
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this.id
  }
  alarm_actions = compact([var.alarm_sns_topic_arn])
}

# alarm_sns_topic_arnが未設定の場合はイベント通知先が無いため作成しない。
# (envs/dev/main.tfでは循環モジュール参照を避けるため、module.alarmsのSNSトピックを
#  module.rdsへは渡していない。個別に通知したい場合のみalarm_sns_topic_arnを指定する)
resource "aws_db_event_subscription" "this" {
  count = var.alarm_sns_topic_arn != null ? 1 : 0

  name        = "${var.project}-${var.env}-rds-events"
  sns_topic   = var.alarm_sns_topic_arn
  source_type = "db-instance"
  source_ids  = [aws_db_instance.this.id]

  event_categories = [
    "failover",
    "failure",
    "low storage",
    "maintenance",
    "notification",
  ]
}
