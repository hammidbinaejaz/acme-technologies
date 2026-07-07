#!/usr/bin/env bash
# =============================================================================
# Import existing ACME infrastructure into Terraform state
# =============================================================================
# Run from project root after: cd terraform && terraform init
# Usage: ./scripts/terraform-import.sh
# =============================================================================
set -euo pipefail

cd "$(dirname "$0")/../terraform"

REGION="ap-south-1"
ACCOUNT="792612172631"

import_resource() {
  local resource="$1"
  local id="$2"
  echo "==> Importing $resource ($id)"
  if terraform state show "$resource" &>/dev/null; then
    echo "    Already in state, skipping."
  else
    terraform import "$resource" "$id"
  fi
}

echo "=== Networking ==="
import_resource 'aws_vpc.main' 'vpc-06e912d2bc6e1644f'
import_resource 'aws_internet_gateway.main' 'igw-0c159335f552407bc'

import_resource 'aws_subnet.public["ap-south-1a"]' 'subnet-0be7abcf5ff657447'
import_resource 'aws_subnet.public["ap-south-1b"]' 'subnet-022bb19b588ebd445'
import_resource 'aws_subnet.private["ap-south-1a"]' 'subnet-09a09df39bf3c0d02'
import_resource 'aws_subnet.private["ap-south-1b"]' 'subnet-0fccceb455740f86f'
import_resource 'aws_subnet.rds["ap-south-1a"]' 'subnet-0a5985a5de14030a9'
import_resource 'aws_subnet.rds["ap-south-1b"]' 'subnet-02f1fd7358121ef9b'
import_resource 'aws_subnet.rds["ap-south-1c"]' 'subnet-02e22093a111ae2f3'

import_resource 'aws_route_table.public' 'rtb-0f7dc0276daab4954'
import_resource 'aws_route_table.private["ap-south-1a"]' 'rtb-0bf0e3ba70d12375f'
import_resource 'aws_route_table.private["ap-south-1b"]' 'rtb-0cbc1d241869d2d33'
import_resource 'aws_route_table.rds' 'rtb-057625c4e42755d60'
import_resource 'aws_default_route_table.main' 'rtb-0c697b6235d3d20e6'

import_resource 'aws_route_table_association.public["ap-south-1a"]' 'subnet-0be7abcf5ff657447/rtb-0f7dc0276daab4954'
import_resource 'aws_route_table_association.public["ap-south-1b"]' 'subnet-022bb19b588ebd445/rtb-0f7dc0276daab4954'
import_resource 'aws_route_table_association.private["ap-south-1a"]' 'subnet-09a09df39bf3c0d02/rtb-0bf0e3ba70d12375f'
import_resource 'aws_route_table_association.private["ap-south-1b"]' 'subnet-0fccceb455740f86f/rtb-0cbc1d241869d2d33'
import_resource 'aws_route_table_association.rds["ap-south-1a"]' 'subnet-0a5985a5de14030a9/rtb-057625c4e42755d60'
import_resource 'aws_route_table_association.rds["ap-south-1b"]' 'subnet-02f1fd7358121ef9b/rtb-057625c4e42755d60'
import_resource 'aws_route_table_association.rds["ap-south-1c"]' 'subnet-02e22093a111ae2f3/rtb-057625c4e42755d60'

import_resource 'aws_vpc_endpoint.s3' 'vpce-043021fad660b766f'

echo "=== Security ==="
import_resource 'aws_default_network_acl.main' 'acl-007ed35b1e075abb0'
import_resource 'aws_security_group.web' 'sg-060dff59ce9b064d9'
import_resource 'aws_security_group.ec2_rds' 'sg-07afcf12776b07559'
import_resource 'aws_security_group.rds_ec2' 'sg-074f87f9cc25fa5a6'
import_resource 'aws_security_group.db_console' 'sg-0f2bdfaa5fcb6266c'

echo "=== IAM ==="
import_resource 'aws_iam_role.administrator' 'AdministratorRole'
import_resource 'aws_iam_role.devops' 'DevOpsRole'
import_resource 'aws_iam_role.readonly' 'ReadOnlyRole'
import_resource 'aws_iam_role.ec2_cloudwatch' 'EC2CloudWatchRole'
import_resource 'aws_iam_instance_profile.ec2_cloudwatch' 'EC2CloudWatchRole'

import_resource 'aws_iam_role_policy_attachment.administrator' 'AdministratorRole/arn:aws:iam::aws:policy/AdministratorAccess'
import_resource 'aws_iam_role_policy_attachment.devops' 'DevOpsRole/arn:aws:iam::aws:policy/PowerUserAccess'
import_resource 'aws_iam_role_policy_attachment.readonly_ai_devops' 'ReadOnlyRole/arn:aws:iam::aws:policy/AIDevOpsAgentReadOnlyAccess'
import_resource 'aws_iam_role_policy_attachment.readonly_ai_ops' 'ReadOnlyRole/arn:aws:iam::aws:policy/AIOpsReadOnlyAccess'
import_resource 'aws_iam_role_policy_attachment.ec2_cloudwatch_agent' 'EC2CloudWatchRole/arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy'
import_resource 'aws_iam_role_policy_attachment.ec2_cloudwatch_ssm' 'EC2CloudWatchRole/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore'

echo "=== EC2 ==="
import_resource 'aws_instance.app' 'i-0e5d717fbad842b24'

echo "=== RDS ==="
import_resource 'aws_db_subnet_group.main' 'rds-ec2-db-subnet-group-1'
import_resource 'aws_db_instance.main' 'acme-db'

echo "=== S3 ==="
import_resource 'aws_s3_bucket.assets' 'acme-assets-applications'
import_resource 'aws_s3_bucket.backups' 'acme-backup-files'
import_resource 'aws_s3_bucket.uploads' 'acme-uploads-customer'
import_resource 'aws_s3_bucket_versioning.assets' 'acme-assets-applications'
import_resource 'aws_s3_bucket_versioning.backups' 'acme-backup-files'
import_resource 'aws_s3_bucket_versioning.uploads' 'acme-uploads-customer'
import_resource 'aws_s3_bucket_server_side_encryption_configuration.assets' 'acme-assets-applications'
import_resource 'aws_s3_bucket_server_side_encryption_configuration.backups' 'acme-backup-files'
import_resource 'aws_s3_bucket_server_side_encryption_configuration.uploads' 'acme-uploads-customer'
import_resource 'aws_s3_bucket_lifecycle_configuration.assets' 'acme-assets-applications'
import_resource 'aws_s3_bucket_lifecycle_configuration.backups' 'acme-backup-files'
import_resource 'aws_s3_bucket_lifecycle_configuration.uploads' 'acme-uploads-customer'

echo "=== Monitoring ==="
import_resource 'aws_cloudwatch_log_group.system' '/acme/system'
import_resource 'aws_cloudwatch_log_group.nginx_access' '/acme/nginx/access'
import_resource 'aws_cloudwatch_log_group.nginx_error' '/acme/nginx/error'
import_resource 'aws_cloudwatch_log_group.application' '/acme/application'
import_resource 'aws_sns_topic.alerts' "arn:aws:sns:${REGION}:${ACCOUNT}:acme-alerts"
import_resource 'aws_sns_topic_subscription.email' "arn:aws:sns:${REGION}:${ACCOUNT}:acme-alerts:4d2c952b-f1f6-4aa3-90b4-9d77967f74e5"
import_resource 'aws_cloudwatch_metric_alarm.high_cpu' 'HighCPUAlarm'
import_resource 'aws_cloudwatch_metric_alarm.low_disk' 'LowDiskSpaceAlarm'
import_resource 'aws_cloudwatch_metric_alarm.instance_status' 'InstanceStatusFailureAlarm'

echo ""
echo "=== Security group rules (manual step) ==="
echo "Run the following to discover SG rule IDs, then import each rule:"
echo ""
echo "  aws ec2 describe-security-group-rules --filters Name=group-id,Values=sg-060dff59ce9b064d9 --output table"
echo "  aws ec2 describe-security-group-rules --filters Name=group-id,Values=sg-07afcf12776b07559 --output table"
echo "  aws ec2 describe-security-group-rules --filters Name=group-id,Values=sg-074f87f9cc25fa5a6 --output table"
echo "  aws ec2 describe-security-group-rules --filters Name=group-id,Values=sg-0f2bdfaa5fcb6266c --output table"
echo ""
echo "Then: terraform import aws_vpc_security_group_ingress_rule.web_http <rule-id>"
echo ""
echo "=== Done ==="
echo "Run: terraform plan"
