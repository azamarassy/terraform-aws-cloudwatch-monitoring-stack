# CloudWatchアラーム通知用のSNSトピック
resource "aws_sns_topic" "alarm_topic" {
  name = var.sns_cloudwatch_alarm_topic

  tags = {
    Name = "cloudwatch-sns-alarm-topic"
  }
}

# SNS通知先メールアドレスの購読設定
resource "aws_sns_topic_subscription" "alarm_email_subscription" {
  topic_arn = aws_sns_topic.alarm_topic.arn
  protocol  = "email"
  endpoint  = var.alarm_notification_email
}