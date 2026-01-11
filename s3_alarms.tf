# ==================================================================================================
# S3監視アラームの共通設定 (Locals)
# ==================================================================================================

locals {
  # TBをバイトに変換する係数 (1TB = 1024^4 Bytes)
  tb_to_bytes = 1024 * 1024 * 1024 * 1024

  # S3アラームの構成マップ
  s3_alarm_config = {
    "BucketSizeBytes" = {
      name         = "BucketSizeBytes-Increase"
      metric       = "BucketSizeBytes"
      threshold    = var.s3_bucket_size_bytes_increase_threshold_tb * local.tb_to_bytes
      storage_type = "StandardStorage"
      description  = "S3バケットの総容量が${var.s3_bucket_size_bytes_increase_threshold_tb}TBを超過しました。不要なデータが蓄積されていないか確認してください。"
    },
    "NumberOfObjects" = {
      name         = "NumberOfObjects-Increase"
      metric       = "NumberOfObjects"
      threshold    = var.s3_number_of_objects_increase_threshold
      storage_type = "AllStorageTypes"
      description  = "S3バケット内のオブジェクト数が${var.s3_number_of_objects_increase_threshold}個を超過しました。異常な書き込みが発生していないか確認してください。"
    }
  }
}

# ==================================================================================================
# S3監視アラームの動的生成
# ==================================================================================================

resource "aws_cloudwatch_metric_alarm" "s3_storage_alarms" {
  for_each = local.s3_alarm_config

  alarm_name          = "${var.s3_bucket_name}-${each.value.name}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  
  # S3のストレージメトリクスは通常1日1回報告されるため、期間を24時間に設定
  period              = 86400 
  
  metric_name         = each.value.metric
  namespace           = "AWS/S3"
  statistic           = "Average"
  threshold           = each.value.threshold
  alarm_description   = each.value.description
  treat_missing_data  = "notBreaching"

  dimensions = {
    BucketName  = var.s3_bucket_name
    StorageType = each.value.storage_type
  }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = {
    Name = "${var.s3_bucket_name}-${each.value.name}"
  }
}