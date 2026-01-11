# ==================================================================================================
# 1. CloudWatch Logs エクスポート用 S3バケットの設定
# ==================================================================================================

# ログ保存用バケット本体
resource "aws_s3_bucket" "logs_export" {
  bucket        = var.export_logs_bucket
  force_destroy = var.cloudwatch_logs_export_bucket_force_destroy 

  tags = { Name = "cloudwatch-logs-export" }
}

# セキュリティ設定：パブリックアクセスを完全に遮断
resource "aws_s3_bucket_public_access_block" "logs_export" {
  bucket                  = aws_s3_bucket.logs_export.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# セキュリティ設定：サーバーサイド暗号化 (SSE-S3)
resource "aws_s3_bucket_server_side_encryption_configuration" "logs_export" {
  bucket = aws_s3_bucket.logs_export.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# バージョニング設定：ログデータのためコスト削減を優先し無効化（Suspended）
resource "aws_s3_bucket_versioning" "logs_export" {
  bucket = aws_s3_bucket.logs_export.id
  versioning_configuration {
    status = "Suspended"
  }
}


# ==================================================================================================
# 2. 権限設定 (IAM & Bucket Policy)
# ==================================================================================================

# バケットポリシー：CloudWatch Logs サービスが S3 にログを書き込めるよう許可
resource "aws_s3_bucket_policy" "logs_export" {
  bucket = aws_s3_bucket.logs_export.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "AllowCloudWatchLogsExport",
        Effect    = "Allow",
        Principal = { Service = "logs.${var.aws_region}.amazonaws.com" },
        Action    = ["s3:PutObject", "s3:GetBucketAcl"],
        Resource  = [
          aws_s3_bucket.logs_export.arn,
          "${aws_s3_bucket.logs_export.arn}/*"
        ]
      }
    ]
  })
}

# エクスポートタスク用IAMロール
resource "aws_iam_role" "logs_export" {
  name = "cloudwatch-logs-export-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "logs.${var.aws_region}.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

# ==================================================================================================
# 3. CloudWatch Log Groups の一括管理
# ==================================================================================================

locals {
  # 管理するロググループのマップ定義。名称を一箇所で管理
  log_group_definitions = {
    "nginx"  = var.cloudwatch_log_group,
    "python" = "/aws/ec2/python/app",
    "rds"    = "/aws/rds/${var.rds_db_instance_identifier}",
    "s3"     = "/aws/s3/access"
  }
}

resource "aws_cloudwatch_log_group" "all" {
  for_each          = local.log_group_definitions
  name              = each.value
  retention_in_days = var.log_group_retention_in_days

  tags = {
    Name = "${each.key}-log-group"
  }
}