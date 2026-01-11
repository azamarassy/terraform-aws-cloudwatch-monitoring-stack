## CloudWatch Logs 監視項目一覧

| 監視項目 | メトリクス名 (Metric Name) | 説明 | 閾値 | AWS推奨閾値 | 推奨値との一致 |
| --- | --- | --- | --- | --- | --- |
| CloudWatch Logs | `IncomingBytes` | ロググループに転送されたログのバイト数 | 異常な減少 (ログ収集停止の可能性) | 特定の推奨値なし | ワークロード依存 |
| CloudWatch Logs | `IncomingLogEvents` | ロググループに転送されたログイベントの数 | 異常な減少 (ログ収集停止の可能性) | 特定の推奨値なし | ワークロード依存 |