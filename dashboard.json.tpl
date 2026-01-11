{
  "widgets": [
    {
      "type": "text",
      "x": 0,
      "y": 0,
      "width": 24,
      "height": 1,
      "properties": {
        "markdown": "# EC2 Instances Overview"
      }
    },
    {
      "type": "metric",
      "x": 0,
      "y": 1,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/EC2", "StatusCheckFailed_Instance", "InstanceId", "${web_id}"],
          ["AWS/EC2", "StatusCheckFailed_System", "InstanceId", "${web_id}"]
        ],
        "period": 60,
        "stat": "Sum",
        "region": "${region}",
        "title": "Web Server - Status Check Failed",
        "yAxis": {
          "left": {
            "min": 0,
            "max": 1
          }
        }
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 1,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/EC2", "StatusCheckFailed_Instance", "InstanceId", "${app_id}"],
          ["AWS/EC2", "StatusCheckFailed_System", "InstanceId", "${app_id}"]
        ],
        "period": 60,
        "stat": "Sum",
        "region": "${region}",
        "title": "App Server - Status Check Failed",
        "yAxis": {
          "left": {
            "min": 0,
            "max": 1
          }
        }
      }
    },
    {
      "type": "text",
      "x": 0,
      "y": 7,
      "width": 24,
      "height": 1,
      "properties": {
        "markdown": "# RDS Instance Overview"
      }
    },
    {
      "type": "metric",
      "x": 0,
      "y": 8,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "${rds_id}"]
        ],
        "period": 300,
        "stat": "Average",
        "region": "${region}",
        "title": "${rds_id} - CPU Utilization",
        "yAxis": {
          "left": {
            "min": 0,
            "max": 100
          }
        }
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 8,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", "${rds_id}"]
        ],
        "period": 300,
        "stat": "Average",
        "region": "${region}",
        "title": "${rds_id} - Database Connections"
      }
    },
    {
      "type": "metric",
      "x": 0,
      "y": 14,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", "${rds_id}"]
        ],
        "period": 300,
        "stat": "Average",
        "region": "${region}",
        "title": "${rds_id} - Free Storage Space",
        "yAxis": {
          "left": {
            "label": "Bytes"
          }
        }
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 14,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/RDS", "ReadIOPS", "DBInstanceIdentifier", "${rds_id}"],
          ["AWS/RDS", "WriteIOPS", "DBInstanceIdentifier", "${rds_id}"]
        ],
        "period": 300,
        "stat": "Average",
        "region": "${region}",
        "title": "${rds_id} - Read/Write IOPS"
      }
    },
    {
      "type": "text",
      "x": 0,
      "y": 20,
      "width": 24,
      "height": 1,
      "properties": {
        "markdown": "# S3 Bucket Overview"
      }
    },
    {
      "type": "metric",
      "x": 0,
      "y": 21,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/S3", "BucketSizeBytes", "BucketName", "${s3_name}", "StorageType", "StandardStorage"]
        ],
        "period": 86400,
        "stat": "Average",
        "region": "${region}",
        "title": "${s3_name} - Bucket Size (StandardStorage)",
        "yAxis": {
          "left": {
            "label": "Bytes"
          }
        }
      }
    },
    {
      "type": "metric",
      "x": 12,
      "y": 21,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          ["AWS/S3", "NumberOfObjects", "BucketName", "${s3_name}", "StorageType", "AllStorageTypes"]
        ],
        "period": 86400,
        "stat": "Average",
        "region": "${region}",
        "title": "${s3_name} - Number of Objects"
      }
    }
  ]
}