# ==================================================================================================
# 1. 既存リソースの取得 (Data Sources)
# ==================================================================================================

# Role: web の実行中インスタンスを取得
data "aws_instances" "web_servers" {
  filter {
    name   = "instance-state-name"
    values = ["running"]
  }
  filter {
    name   = "tag:Role" # 'Role'タグが'web'のインスタンスを対象
    values = ["web"]
  }
  filter {
    name   = "tag:Monitoring" # 'Monitoring'タグが'enabled'のインスタンスも対象
    values = ["enabled"]
  }
}

# Role: app の実行中インスタンスを取得
data "aws_instances" "app_servers" {
  filter {
    name   = "instance-state-name"
    values = ["running"]
  }
  filter {
    name   = "tag:Role" # 'Role'タグが'app'のインスタンスを対象
    values = ["app"]
  }
  filter {
    name   = "tag:Monitoring" # 'Monitoring'タグが'enabled'のインスタンスも対象
    values = ["enabled"]
  }
}

# ==================================================================================================
# 2. 共通設定の定義 (Locals)
# ==================================================================================================

locals {
  # 監視対象サーバーの定義。新しい役割が増えた場合はここに追加するだけでOK
  monitored_instances = {
    "web" = { id = var.web_server_instance_id, label = "Webサーバー" }
    "app" = { id = var.app_server_instance_id, label = "Appサーバー" }
  }
}

# ==================================================================================================
# 3. CloudWatch アラーム定義
# ==================================================================================================

# --------------------------------------------------------------------------------------------------
# ステータスチェック系 (インスタンス / システム)
# --------------------------------------------------------------------------------------------------

# インスタンスステータスチェック失敗（OSハングアップやソフトウェア障害など）
resource "aws_cloudwatch_metric_alarm" "status_check_failed_instance" {
  for_each            = local.monitored_instances
  alarm_name          = "${each.key}-server-StatusCheckFailedInstance"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "StatusCheckFailed_Instance"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "${each.value.label}のインスタンスステータスチェックが失敗しました。"
  treat_missing_data  = "breaching"

  dimensions = { InstanceId = each.value.id }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = { Name = "${each.key}-server-StatusCheckFailedInstance" }
}

# システムステータスチェック失敗（AWS基盤側のハードウェア障害など）
resource "aws_cloudwatch_metric_alarm" "status_check_failed_system" {
  for_each            = local.monitored_instances
  alarm_name          = "${each.key}-server-StatusCheckFailedSystem"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "StatusCheckFailed_System"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "${each.value.label}のシステムステータスチェックが失敗しました。"
  treat_missing_data  = "breaching"

  dimensions = { InstanceId = each.value.id }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = { Name = "${each.key}-server-StatusCheckFailedSystem" }
}

# --------------------------------------------------------------------------------------------------
# EBS パフォーマンスクレジット系 (バーストクレジット / I/Oクレジット)
# --------------------------------------------------------------------------------------------------

# EBSバーストクレジット残量低下 (gp2ボリュームなどのパフォーマンス低下リスク)
resource "aws_cloudwatch_metric_alarm" "burst_balance_low" {
  for_each            = local.monitored_instances
  alarm_name          = "${each.key}-server-BurstBalance-Low"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "BurstBalance"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.ec2_burst_balance_threshold
  alarm_description   = "${each.value.label}のEBSバーストクレジット使用率が${var.ec2_burst_balance_threshold}%を下回りました。"
  treat_missing_data  = "notBreaching"

  dimensions = { InstanceId = each.value.id }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = { Name = "${each.key}-server-BurstBalance-Low" }
}

# EBS I/Oパフォーマンスクレジット残量低下
resource "aws_cloudwatch_metric_alarm" "ebs_io_balance_low" {
  for_each            = local.monitored_instances
  alarm_name          = "${each.key}-server-EBSIOBalance-Low"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "EBSIOBalance%"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.ec2_ebs_io_balance_threshold
  alarm_description   = "${each.value.label}のEBS I/Oパフォーマンスクレジット残量が${var.ec2_ebs_io_balance_threshold}%を下回りました。"
  treat_missing_data  = "notBreaching"

  dimensions = { InstanceId = each.value.id }

  alarm_actions = [aws_sns_topic.alarm_topic.arn]
  ok_actions    = [aws_sns_topic.alarm_topic.arn]

  tags = { Name = "${each.key}-server-EBSIOBalance-Low" }
}