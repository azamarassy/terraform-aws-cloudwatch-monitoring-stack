# ==================================================================================================
# ストレージ & 通知設定の出力
# ==================================================================================================

output "cloudwatch_logs_export_bucket_arn" {
  description = "CloudWatch Logsのアーカイブデータが保存されるS3バケットのARN。バケットポリシーやIAM設定での参照に使用します。"
  value       = aws_s3_bucket.logs_export.arn
}

output "alarm_sns_topic_arn" {
  description = "アラーム通知が送信されるSNSトピックのARN。外部ツール（PagerDuty等）との連携や、追加のアラーム設定に使用します。"
  value       = aws_sns_topic.alarm_topic.arn
}

# ==================================================================================================
# CloudWatch Log Groups の出力
# ==================================================================================================
# ※ aws_cloudwatch_log_group.all[key] の形式で、リファクタリング後のリソースを参照します。

output "nginx_access_log_group_name" {
  description = "Nginxのアクセス/エラーログを収集するLog Group名。CloudWatch Logsエージェント（cwagent）の設定に使用します。"
  value       = aws_cloudwatch_log_group.all["nginx"].name
}

output "python_app_log_group_name" {
  description = "Pythonアプリケーションのログを収集するLog Group名。アプリ側のロギングライブラリやハンドラの設定に使用します。"
  value       = aws_cloudwatch_log_group.all["python"].name
}

output "rds_log_group_name" {
  description = "監視対象RDSインスタンスの各種ログ（エラーログ、スロークエリログ等）が格納されるLog Group名です。"
  value       = aws_cloudwatch_log_group.all["rds"].name
}

output "s3_access_log_group_name" {
  description = "S3バケットに対するアクセスリクエストの詳細ログが格納されるLog Group名です。"
  value       = aws_cloudwatch_log_group.all["s3"].name
}