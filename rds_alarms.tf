# ==================================================================================================
# RDS監視アラームの共通設定 (Locals)
# ==================================================================================================

locals {
  # GBをバイトに変換する係数
  gb_to_bytes = 1024 * 1024 * 1024

  # RDSアラームの定義マップ
  # 各メトリクスの特性（閾値、比較演算子、期間など）をここで一括管理します。
  rds_alarm_config = {
    "CPUUtilization" = {
      name     = "CPUUtilization-High"
      operator = "GreaterThanOrEqualToThreshold"
      periods  = 2
      thresh   = var.rds_cpu_utilization_threshold
      desc     = "CPU使用率が${var.rds_cpu_utilization_threshold}%を超えました。"
      missing  = "notBreaching"
    },
    "DatabaseConnections" = {
      name     = "DatabaseConnections-High"
      operator = "GreaterThanOrEqualToThreshold"
      periods  = 2
      thresh   = var.rds_database_connections_threshold
      desc     = "DBコネクション数が閾値を超えました。"
      missing  = "notBreaching"
    },
    "FreeStorageSpace" = {
      name     = "FreeStorageSpace-Low"
      operator = "LessThanOrEqualToThreshold"
      periods  = 1
      thresh   = var.rds_free_storage_space_threshold_gb * local.gb_to_bytes
      desc     = "空きストレージが${var.rds_free_storage_space_threshold_gb}GB以下です。枯渇に注意してください。"
      missing  = "breaching" # 空き容量不足は深刻なため、不明時もアラーム扱い
    },
    "ReadIOPS" = {
      name     = "ReadIOPS-High"
      operator = "GreaterThanThreshold"
      periods  = 3
      thresh   = var.rds_read_write_iops_threshold
      desc     = "読み取りIOPSが継続的に高いです。I/Oボトルネックの可能性があります。"
      missing  = "notBreaching"
    },
    "WriteIOPS" = {
      name     = "WriteIOPS-High"
      operator = "GreaterThanThreshold"
      periods  = 3
      thresh   = var.rds_read_write_iops_threshold
      desc     = "書き込みIOPSが継続的に高いです。I/Oボトルネックの可能性があります。"
      missing  = "notBreaching"
    },
    "DiskQueueDepth" = {
      name     = "DiskQueueDepth-High"
      operator = "GreaterThanThreshold"
      periods  = 3
      thresh   = var.rds_disk_queue_depth_threshold
      desc     = "ディスクキュー深度が高いです。ストレージ性能が限界に近い可能性があります。"
      missing  = "notBreaching"
    },
    "SwapUsage" = {
      name     = "SwapUsage-High"
      operator = "GreaterThanThreshold"
      periods  = 1
      thresh   = 0
      desc     = "スワップが発生しました。物理メモリが不足しています。"
      missing  = "notBreaching"
    },
    "FreeableMemory" = {
      name     = "FreeableMemory-Low"
      operator = "LessThanOrEqualToThreshold"
      periods  = 2
      thresh   = var.rds_freeable_memory_threshold_gb * local.gb_to_bytes
      desc     = "空きメモリが${var.rds_freeable_memory_threshold_gb}GBを下回りました。"
      missing  = "breaching"
    },
    "EBSByteBalance" = {
      name     = "EBSByteBalance-Low"
      metric   = "EBSByteBalance%" # メトリクス名に%が入るため個別に指定
      operator = "LessThanOrEqualToThreshold"
      periods  = 2
      thresh   = var.rds_ebs_balance_threshold
      desc     = "EBSスループットクレジット残量が${var.rds_ebs_balance_threshold}%以下です。"
      missing  = "notBreaching"
    },
    "EBSIOBalance" = {
      name     = "EBSIOBalance-Low"
      metric   = "EBSIOBalance%"
      operator = "LessThanOrEqualToThreshold"
      periods  = 2
      thresh   = var.rds_ebs_balance_threshold
      desc     = "EBS I/Oクレジット残量が${var.rds_ebs_balance_threshold}%以下です。"
      missing  = "notBreaching"
    }
  }
}

# ==================================================================================================
# RDS監視アラームの動的生成
# ==================================================================================================

resource "aws_cloudwatch_metric_alarm" "rds_alarms" {
  for_each = local.rds_alarm_config

  alarm_name          = "${var.rds_db_instance_identifier}-${each.value.name}"
  comparison_operator = each.value.operator
  evaluation_periods  = each.value.periods
  
  # metricプロパティがあればそれを使い、なければmapのキー（ReadIOPSなど）をメトリクス名とする
  metric_name         = lookup(each.value, "metric", each.key)
  
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = each.value.thresh
  alarm_description   = each.value.desc
  treat_missing_data  = each.value.missing

  dimensions = {
    DBInstanceIdentifier = var.rds_db_instance_identifier
  }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = {
    Name = "${var.rds_db_instance_identifier}-${each.value.name}"
  }
}