# AWS CloudWatch Monitoring with Terraform

このリポジトリは、AWS上の主要リソース（EC2, RDS, S3）を監視するためのCloudWatchダッシュボード、アラーム、およびログ管理を自動化するTerraformコードを含んでいます。

## 概要

このプロジェクトでは、以下のインフラ監視環境を構築します。

* **CloudWatch Dashboard**: EC2、RDS、S3のメトリクスを一覧化。
* **CloudWatch Alarms**: CPU使用率、ステータスチェック、ストレージ残量、IOPS、ネットワーク帯域などの異常を監視。
* **SNS Notifications**: アラーム発生時に指定したメールアドレスへ通知。
* **Log Management**: Nginx、Pythonアプリケーション、RDS、S3のロググループ作成と、S3へのライフサイクル付きエクスポート設定。

下記構成図の環境を監視する目的で作成しています。
![構成図](EC2-architecture構成図.jpg)

## 設計意図

監視パラメーターについては、AWSの推奨値に準拠して作成しています。
EC2に関しては詳細な監視をZabbixで行う前提とし、CloudWatchでは最小限の監視のみ設定しています。

## ディレクトリ構成

* `main.tf`: 主要なリソース（ダッシュボード、アラーム、SNS等）の定義。
* `variables.tf`: 変数の定義（デフォルト値を含む）。
* `outputs.tf`: 作成されたリソースのARNやダッシュボードURLの出力。
* `data.tf`: 既存インスタンスなどの情報取得（タグによるフィルタリング）。

## 導入手順

### 1. 前提条件

* Terraformがインストールされていること。
* AWS CLIが設定され、適切な権限（CloudWatch, EC2, RDS, S3, IAM, SNS）があること。

### 2. リポジトリのクローン

```bash
git clone <your-repository-url>
cd <repository-directory>
```

### 3. 変数の設定

`terraform.tfvars` ファイルを作成し、環境に合わせた値を設定してください（**このファイルはGitHubにコミットしないでください**）。

```hcl
aws_region                 = ""
alarm_notification_email   = ""
web_server_instance_id     = ""
app_server_instance_id     = ""
rds_db_instance_identifier = ""
s3_bucket_name             = ""
export_logs_bucket         = ""
dashboard_name             = ""
```