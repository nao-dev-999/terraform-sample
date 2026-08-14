# envs/dev/main.tf
#
# 各モジュールの呼び出し。依存関係は12.1.2「本リポジトリの11モジュール」の表の通り、
# vpc・ecr・config・budgetを起点に、rds・alb・waf・ecs・codepipeline・alarms・security_auditが
# それらの出力を合流させていく構成になっている。

# --- 起点モジュール（他モジュールの出力に依存しない） ---

module "vpc" {
  source = "../../modules/vpc"

  project               = var.project
  env                   = var.env
  vpc_cidr              = var.vpc_cidr
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  availability_zones    = var.availability_zones
  nat_gateway_count     = var.nat_gateway_count
}

module "ecr" {
  source = "../../modules/ecr"

  project = var.project
  env     = var.env
}

module "config" {
  source = "../../modules/config"

  project              = var.project
  env                  = var.env
  notification_emails  = var.config_notification_emails
}

module "budget" {
  source = "../../modules/budget"

  project              = var.project
  env                  = var.env
  monthly_limit_usd    = var.monthly_budget_limit_usd
  notification_emails  = var.budget_notification_emails
}

# --- ALB（module.vpcの出力に依存） ---

module "alb" {
  source = "../../modules/alb"

  project           = var.project
  env               = var.env
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  target_port       = 8080
  health_check_path = "/actuator/health"

  enable_deletion_protection = var.alb_enable_deletion_protection # devでは頻繁に作り直すためfalse。本番環境ではtrueにすること
  maintenance_mode_enabled   = var.alb_maintenance_mode_enabled
}

# --- WAF（module.albの出力に依存） ---

module "waf" {
  source = "../../modules/waf"

  project = var.project
  env     = var.env
  alb_arn = module.alb.alb_arn

  general_rate_limit = var.waf_general_rate_limit
  auth_rate_limit    = var.waf_auth_rate_limit
}

# --- RDS（module.vpcの出力に依存。ECSからのingressはこの下でenv層に定義する） ---

module "rds" {
  source = "../../modules/rds"

  project         = var.project
  env             = var.env
  identifier      = "${var.project}-${var.env}-rds"
  engine          = var.rds_engine
  engine_version  = var.rds_engine_version
  instance_class  = var.rds_instance_class
  database_name   = var.rds_database_name
  master_username = var.rds_master_username
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnet_ids

  multi_az = var.rds_multi_az
  # alarm_sns_topic_arnは意図的に未指定。module.alarmsがmodule.rds.rds_instance_idを
  # 参照する一方、ここでmodule.alarms.sns_topic_arnをmodule.rdsへ渡すと
  # module.rds <-> module.alarmsの循環モジュール参照になってしまうため。
  # RDSの個別アラーム（7.7.3）とmodule.alarmsの集約アラーム（14章）は、本サンプルでは
  # あえて別系統のまま独立させている。
}

# --- ECS（module.vpc / module.alb / module.ecr / module.rds の各出力に依存） ---

module "ecs" {
  source = "../../modules/ecs"

  project             = var.project
  env                 = var.env
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  alb_sg_id           = module.alb.alb_sg_id
  target_group_arn    = module.alb.target_group_arn

  app_image_url    = module.ecr.app_repository_url
  app_image_tag    = var.app_image_tag
  flyway_image_url = module.ecr.flyway_repository_url
  flyway_image_tag = var.flyway_image_tag
  batch_image_url  = module.ecr.batch_repository_url
  batch_image_tag  = var.batch_image_tag

  db_host                = module.rds.rds_endpoint
  db_password_secret_arn = module.rds.rds_secret_arn

  task_cpu      = var.task_cpu
  task_memory   = var.task_memory
  desired_count = var.desired_count
  min_capacity  = var.ecs_min_capacity
  max_capacity  = var.ecs_max_capacity

  batch_schedule_expression = var.batch_schedule_expression
}

# --- モジュール間の循環参照を避けるため、env層で定義するセキュリティグループルール ---
# (12.5.1〜12.5.2参照。ALB<->ECS、RDS<->ECSのいずれも「互いを必要とする」関係にあるため、
#  片方のモジュールにもう片方のSG IDをvariableとして渡すと循環モジュール参照になる)

resource "aws_vpc_security_group_egress_rule" "alb_egress_to_ecs" {
  security_group_id            = module.alb.alb_sg_id
  description                  = "Allow to ECS Fargate tasks (app port)"
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.ecs.ecs_sg_id
}

resource "aws_vpc_security_group_ingress_rule" "rds_ingress_from_ecs" {
  security_group_id            = module.rds.rds_sg_id
  description                  = "Allow from ECS Fargate tasks (PostgreSQL port)"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.ecs.ecs_sg_id
}

# --- CI/CDパイプライン（module.ecr / module.ecs / module.vpc の各出力に依存） ---

module "codepipeline" {
  source = "../../modules/codepipeline"

  project    = var.project
  env        = var.env
  aws_region = var.aws_region

  github_repository       = var.github_repository
  github_branch           = var.github_branch
  enable_manual_approval  = var.enable_manual_approval

  app_repository_url    = module.ecr.app_repository_url
  flyway_repository_url = module.ecr.flyway_repository_url
  ecs_cluster_name       = module.ecs.cluster_name
  ecs_service_name       = module.ecs.service_name

  task_execution_role_arn = module.ecs.task_execution_role_arn
  task_role_arn           = module.ecs.task_role_arn

  flyway_task_definition_family = module.ecs.flyway_task_definition_family
  flyway_subnet_id               = module.vpc.private_subnet_ids[0]
  flyway_sg_id                   = module.ecs.ecs_sg_id

  batch_repository_url         = module.ecr.batch_repository_url
  batch_task_definition_family = module.ecs.batch_task_definition_family

  alarm_sns_topic_arn = module.alarms.sns_topic_arn
}

# --- 監視・アラート（module.ecs / module.alb / module.rds / module.waf の各出力に依存） ---
#
# rds/codepipelineがmodule.alarms.sns_topic_arnを参照する一方、alarmsはmodule.ecs等の
# 出力(cluster_name等)しか必要とせずmodule.rds/codepipelineの出力には依存しないため、
# 循環参照にはならない。

module "alarms" {
  source = "../../modules/alarms"

  project    = var.project
  env        = var.env
  aws_region = var.aws_region

  notification_emails = var.alarm_notification_emails
  app_log_group_name  = module.ecs.app_log_group_name

  ecs_cluster_name = module.ecs.cluster_name
  ecs_service_name = module.ecs.service_name

  alb_arn_suffix               = module.alb.alb_arn_suffix
  alb_target_group_arn_suffix  = module.alb.target_group_arn_suffix

  rds_instance_id  = module.rds.rds_instance_id
  redis_cluster_id = module.ecs.redis_cluster_id

  waf_web_acl_metric_name         = module.waf.web_acl_metric_name
  waf_auth_rate_limit_metric_name = module.waf.auth_rate_limit_metric_name
}

# --- セキュリティ監査（module.configの出力に依存） ---

module "security_audit" {
  source = "../../modules/security_audit"

  project              = var.project
  env                  = var.env
  config_sns_topic_arn = module.config.sns_topic_arn
}
