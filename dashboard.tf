resource "aws_cloudwatch_dashboard" "main_dashboard" {
  dashboard_name = var.dashboard_name

  dashboard_body = templatefile("${path.module}/dashboard.json.tpl", {
    region  = var.aws_region
    web_id  = var.web_server_instance_id
    app_id  = var.app_server_instance_id
    rds_id  = var.rds_db_instance_identifier
    s3_name = var.s3_bucket_name
  })
}