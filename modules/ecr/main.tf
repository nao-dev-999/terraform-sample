# アプリ・Flyway・バッチの3つのコンテナリポジトリ（12.1.2「本リポジトリの11モジュール」参照）
# vpc・config・budgetと同様、他モジュールの出力を必要としない「起点」モジュール

locals {
  repositories = {
    app    = "${var.project}-${var.env}-app"
    flyway = "${var.project}-${var.env}-flyway"
    batch  = "${var.project}-${var.env}-batch"
  }
}

resource "aws_ecr_repository" "this" {
  for_each = local.repositories

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name    = each.value
    Project = var.project
    Env     = var.env
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "直近${var.image_retention_count}件のイメージのみ保持する"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = var.image_retention_count
      }
      action = { type = "expire" }
    }]
  })
}
