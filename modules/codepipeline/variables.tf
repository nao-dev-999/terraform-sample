variable "project" {
  type        = string
  description = "プロジェクト名。リソース名やタグのプレフィックスに使う"
}

variable "env" {
  type        = string
  description = "環境名（dev / staging / prod）"
}

variable "aws_region" {
  type        = string
  description = "CodeBuildの環境変数として渡すAWSリージョン"
}

variable "github_repository" {
  type        = string
  description = "連携するGitHubリポジトリ（\"owner/repo\"形式）"
}

variable "github_branch" {
  type        = string
  default     = "main"
  description = "Sourceステージが参照するブランチ名（トリガー自体はタグpushのため、ブランチはソース取得対象の指定に使う）"
}

variable "app_repository_url" {
  type        = string
  description = "アプリコンテナイメージのECRリポジトリURL"
}

variable "flyway_repository_url" {
  type        = string
  description = "FlywayマイグレーションコンテナイメージのECRリポジトリURL"
}

variable "batch_repository_url" {
  type        = string
  description = "バッチ処理コンテナイメージのECRリポジトリURL"
}

variable "ecs_cluster_name" {
  type        = string
  description = "デプロイ先ECSクラスタ名"
}

variable "ecs_service_name" {
  type        = string
  description = "デプロイ先ECSサービス名"
}

variable "task_execution_role_arn" {
  type        = string
  description = "CodeBuildがiam:PassRoleする、ECSタスク実行ロールのARN"
}

variable "task_role_arn" {
  type        = string
  description = "CodeBuildがiam:PassRoleする、ECSタスクロールのARN"
}

variable "flyway_task_definition_family" {
  type        = string
  description = "Flywayマイグレーション用タスク定義のfamily名"
}

variable "flyway_subnet_id" {
  type        = string
  description = "CodeBuildがFlywayタスクをRunTaskする際に使うプライベートサブネットID"
}

variable "flyway_sg_id" {
  type        = string
  description = "CodeBuildがFlywayタスクをRunTaskする際に使うセキュリティグループID"
}

variable "batch_task_definition_family" {
  type        = string
  description = "バッチ処理用タスク定義のfamily名"
}

variable "alarm_sns_topic_arn" {
  type        = string
  default     = null
  description = "パイプライン失敗通知・承認ステージ通知の送信先SNSトピックARN"
}

variable "enable_manual_approval" {
  type        = bool
  default     = false
  description = "trueにするとBuildとDeployの間に手動承認ステージを追加する。本番デプロイ前の承認フロー（10.9.2参照）に使う"
}
