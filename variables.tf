# ==================================================================================================
# 基本設定 (Basic Settings)
# ==================================================================================================

variable "aws_region" {
  description = "AWSリソースをデプロイするリージョン（例: ap-northeast-1）"
  type        = string
}

variable "num_str" {
  description = "リソース名等に付与する識別用の数値文字列"
  type        = string
}

variable "dashboard_name" {
  description = "CloudWatchダッシュボードの表示名"
  type        = string
}

# ==================================================================================================
# 通知設定 (Notification Settings)
# ==================================================================================================

variable "alarm_notification_email" {
  description = "アラーム発生時に通知を受け取るEメールアドレス"
  type        = string
}

variable "sns_cloudwatch_alarm_topic" {
  description = "アラーム通知用に使用するSNSトピックの名称"
  type        = string
}

# ==================================================================================================
# 監視対象リソース情報 (Target Resource IDs)
# ==================================================================================================

variable "web_server_instance_id" {
  description = "監視対象とするWebサーバーのEC2インスタンスID"
  type        = string
}

variable "app_server_instance_id" {
  description = "監視対象とするアプリケーションサーバーのEC2インスタンスID"
  type        = string
}

variable "rds_db_instance_identifier" {
  description = "監視対象とするRDSインスタンスの識別子"
  type        = string
}

variable "s3_bucket_name" {
  description = "監視対象とする（ストレージ使用量等を監視する）メインのS3バケット名"
  type        = string
}

variable "monitored_ec2_instances" {
  description = "監視対象EC2の定義（キー:論理名, name_tag:Nameタグ値, roles:役割リスト）。動的なフィルタリングに使用"
  type = map(object({
    name_tag = string
    roles    = list(string)
  }))
}

# ==================================================================================================
# ログ管理設定 (Logging & Export Settings)
# ==================================================================================================

variable "cloudwatch_log_group" {
  description = "メインで使用するCloudWatch Logsグループの名称"
  type        = string
}

variable "log_group_retention_in_days" {
  description = "CloudWatch Logsのログ保持期間（日数）。期限を過ぎたログは自動削除されます"
  type        = number
  default     = 7
}

variable "export_logs_bucket" {
  description = "CloudWatch Logsからアーカイブを出力するためのS3バケット名"
  type        = string
}

variable "cloudwatch_logs_export_bucket_force_destroy" {
  description = "Terraform destroy時にログエクスポート用バケットの中身を強制削除するかどうか（本番環境ではfalse推奨）"
  type        = bool
  default     = false
}

# ==================================================================================================
# アラーム閾値設定 - EC2 (Thresholds: EC2)
# ==================================================================================================

variable "ec2_cpu_utilization_threshold" {
  description = "EC2 CPU使用率アラームの閾値（パーセント）"
  type        = number
  default     = 80
}

variable "ec2_disk_read_write_bytes_threshold" {
  description = "EC2 インスタンスストア/EBSの読み書き合計バイト数アラームの閾値（バイト/5分間）"
  type        = number
  default     = 10000000
}

variable "ec2_network_in_out_threshold" {
  description = "EC2 ネットワーク送受信合計バイト数アラームの閾値（バイト/5分間）"
  type        = number
  default     = 50000000
}

variable "ec2_burst_balance_threshold" {
  description = "EC2 EBSバーストクレジット残量アラームの閾値（パーセント）"
  type        = number
  default     = 10
}

variable "ec2_ebs_io_balance_threshold" {
  description = "EC2 EBS I/Oパフォーマンスクレジット残量アラームの閾値（パーセント）"
  type        = number
  default     = 0.1
}

# ==================================================================================================
# アラーム閾値設定 - RDS (Thresholds: RDS)
# ==================================================================================================

variable "rds_cpu_utilization_threshold" {
  description = "RDS CPU使用率アラームの閾値（パーセント）"
  type        = number
  default     = 90
}

variable "rds_database_connections_threshold" {
  description = "RDS DB接続数（最大接続数に対する割合等）のアラーム閾値（パーセント）"
  type        = number
  default     = 90
}

variable "rds_free_storage_space_threshold_gb" {
  description = "RDS ストレージ空き容量アラームの閾値（GB）"
  type        = number
  default     = 10
}

variable "rds_read_write_iops_threshold" {
  description = "RDS ディスクIOPS（読み書き合計）アラームの閾値"
  type        = number
  default     = 5000
}

variable "rds_disk_queue_depth_threshold" {
  description = "RDS ディスクキュー深度（未処理のI/Oリクエスト数）アラームの閾値"
  type        = number
  default     = 64
}

variable "rds_freeable_memory_threshold_gb" {
  description = "RDS 空きメモリ容量アラームの閾値（GB）"
  type        = number
  default     = 1
}

variable "rds_ebs_balance_threshold" {
  description = "RDS EBSスループット/I/Oクレジット残量アラームの閾値（パーセント）"
  type        = number
  default     = 0.1
}

# ==================================================================================================
# アラーム閾値設定 - S3 & Application (Thresholds: Others)
# ==================================================================================================

variable "s3_bucket_size_bytes_increase_threshold_tb" {
  description = "S3バケットの合計サイズが急増したと判断する閾値（TB）"
  type        = number
  default     = 1
}

variable "s3_number_of_objects_increase_threshold" {
  description = "S3バケット内のオブジェクト数が急増したと判断する閾値（個数）"
  type        = number
  default     = 1000000
}

variable "nginx_response_time_threshold" {
  description = "Nginxのレスポンス遅延を検知する閾値（秒）"
  type        = number
  default     = 1.0
}