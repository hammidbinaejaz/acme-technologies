# =============================================================================
# Outputs
# =============================================================================

output "vpc_id" {
  description = "ID of the ACME VPC."
  value       = aws_vpc.main.id
}

output "ec2_instance_id" {
  description = "Application EC2 instance ID."
  value       = aws_instance.app.id
}

output "ec2_public_ip" {
  description = "Public IP address of the application server."
  value       = aws_instance.app.public_ip
}

output "ec2_private_ip" {
  description = "Private IP address of the application server."
  value       = aws_instance.app.private_ip
}

output "rds_endpoint" {
  description = "RDS MySQL connection endpoint (host:port)."
  value       = aws_db_instance.main.endpoint
}

output "rds_address" {
  description = "RDS MySQL hostname."
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "RDS MySQL port."
  value       = aws_db_instance.main.port
}

output "s3_bucket_assets" {
  description = "S3 bucket for application assets."
  value       = aws_s3_bucket.assets.id
}

output "s3_bucket_backups" {
  description = "S3 bucket for backup files."
  value       = aws_s3_bucket.backups.id
}

output "s3_bucket_uploads" {
  description = "S3 bucket for customer uploads."
  value       = aws_s3_bucket.uploads.id
}

output "sns_alerts_topic_arn" {
  description = "ARN of the acme-alerts SNS topic."
  value       = aws_sns_topic.alerts.arn
}

output "cloudwatch_log_groups" {
  description = "CloudWatch Log Group names."
  value = [
    aws_cloudwatch_log_group.system.name,
    aws_cloudwatch_log_group.nginx_access.name,
    aws_cloudwatch_log_group.nginx_error.name,
    aws_cloudwatch_log_group.application.name,
  ]
}

output "application_urls" {
  description = "Application HTTP endpoints (via nginx on port 80)."
  value = {
    landing = "http://${aws_instance.app.public_ip}/"
    api     = "http://${aws_instance.app.public_ip}/api"
    health  = "http://${aws_instance.app.public_ip}/health"
    db      = "http://${aws_instance.app.public_ip}/db"
  }
}

# =============================================================================
# FUTURE: Amazon Route 53
# =============================================================================
# Route 53 was not implemented in the manual deployment. When a domain is ready:
#
#   1. Create an aws_route53_zone resource for your domain (e.g. acme-tech.com).
#      terraform import aws_route53_zone.main Z1234567890ABC
#
#   2. Create an A record pointing to the EC2 public IP (or CloudFront distro):
#      resource "aws_route53_record" "app" {
#        zone_id = aws_route53_zone.main.zone_id
#        name    = "app.acme-tech.com"
#        type    = "A"
#        ttl     = 300
#        records = [aws_instance.app.public_ip]
#      }
#
#   3. For production, prefer an alias record to CloudFront or an ALB instead
#      of a bare EC2 IP (see networking.tf CloudFront comments).
#
#   4. Add ACM certificate validation records in the same hosted zone for HTTPS.
# =============================================================================
