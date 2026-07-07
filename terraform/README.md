# ACME Technologies — Terraform Infrastructure

Production-quality Terraform configuration that mirrors the manually deployed AWS infrastructure in **ap-south-1 (Mumbai)**.

## Architecture

```
Internet
   │
   ▼
┌─────────────────────────────────────────────────────────────┐
│  VPC 10.0.0.0/16 (acme-prod-vpc-vpc)                        │
│                                                             │
│  Public Subnets (1a, 1b)                                    │
│    └── EC2 t3.micro — nginx → Node.js/PM2 (port 3000)      │
│        HTTP :80 only | SSM Session Manager | no SSH         │
│                                                             │
│  Private Subnets (1a, 1b) + S3 Gateway Endpoint             │
│                                                             │
│  RDS Private Subnets (1a, 1b, 1c)                           │
│    └── RDS MySQL 8.4 (acme-db) — private only               │
└─────────────────────────────────────────────────────────────┘

S3: acme-assets-applications | acme-backup-files | acme-uploads-customer
Monitoring: CloudWatch Agent + SNS acme-alerts + 3 alarms
Logging: /acme/system | /acme/nginx/access | /acme/nginx/error | /acme/application
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.9.0`
- [AWS CLI](https://aws.amazon.com/cli/) configured (`aws configure`)
- IAM permissions to read/write all resources in the account

## Quick Start (Import Existing Infrastructure)

```bash
cd terraform

# 1. Configure secrets
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — set db_password and sns_alert_email

# 2. Initialise Terraform
terraform init

# 3. Import all existing resources (run the import script)
chmod +x import.sh
./import.sh

# 4. Verify — expect minimal or zero drift
terraform plan

# 5. Apply only if plan shows acceptable corrections
terraform apply
```

## Manual Deploy (New Environment)

If deploying to a **new** account/region (not importing):

```bash
terraform init
cp terraform.tfvars.example terraform.tfvars   # fill in values
terraform plan
terraform apply
```

## Architecture Diagram

Live AWS architecture diagram: [`../architecture/architecture-diagram.png`](../architecture/architecture-diagram.png)

## Project Structure

| File | Purpose |
|------|---------|
| `versions.tf` | Terraform & provider version constraints |
| `provider.tf` | AWS provider configuration |
| `variables.tf` | Input variables |
| `terraform.tfvars.example` | Example variable values |
| `networking.tf` | VPC, subnets, IGW, route tables, S3 VPC endpoint |
| `security.tf` | Security groups, default NACL |
| `iam.tf` | IAM roles & EC2 instance profile |
| `ec2.tf` | Application EC2 instance |
| `rds.tf` | RDS MySQL database |
| `s3.tf` | S3 buckets with versioning, encryption, lifecycle |
| `monitoring.tf` | CloudWatch logs, SNS, alarms |
| `outputs.tf` | Key outputs (EC2 IP, RDS endpoint, S3 names) |
| `import.sh` | Automated import script for existing resources |

## Key Outputs

After apply:

```bash
terraform output ec2_public_ip
terraform output rds_endpoint
terraform output s3_bucket_assets
```

## Import Reference

Every resource block includes a `# terraform import ...` comment. Key imports:

```bash
# Networking
terraform import aws_vpc.main vpc-06e912d2bc6e1644f
terraform import aws_internet_gateway.main igw-0c159335f552407bc
terraform import aws_subnet.public[\"ap-south-1a\"] subnet-0be7abcf5ff657447

# Compute
terraform import aws_instance.app i-0e5d717fbad842b24

# Database
terraform import aws_db_instance.main acme-db

# S3
terraform import aws_s3_bucket.assets acme-assets-applications

# Monitoring
terraform import aws_sns_topic.alerts arn:aws:sns:ap-south-1:792612172631:acme-alerts
terraform import aws_cloudwatch_log_group.system /acme/system
```

Run `./import.sh` for the complete list.

### Security Group Rules

SG rules use the newer `aws_vpc_security_group_*_rule` resources. Find rule IDs:

```bash
aws ec2 describe-security-group-rules \
  --filters Name=group-id,Values=sg-060dff59ce9b064d9 \
  --query 'SecurityGroupRules[*].[SecurityGroupRuleId,Description]' \
  --output table
```

Then import each rule:

```bash
terraform import aws_vpc_security_group_ingress_rule.web_http sgr-xxxxxxxx
```

## Not Implemented (By Design)

| Service | Status | Notes |
|---------|--------|-------|
| **CloudFront** | Not deployed | Account verification blocked. See `networking.tf` comments. |
| **Route 53** | Not deployed | See `outputs.tf` for future DNS setup. |

## On-Instance Configuration (Not Managed by Terraform)

These are configured on the EC2 instance itself:

- **nginx** reverse proxy (`/etc/nginx/default.d/proxy.conf`)
- **Node.js** Express app (`~/acme-app/app.js`)
- **PM2** process manager
- **CloudWatch Agent** (`/opt/aws/amazon-cloudwatch-agent/etc/`)
- **rsyslog** for `/var/log/messages`

Consider adding Ansible, SSM Documents, or `user_data` for full automation in a future iteration.

## IAM Roles

| Role | Policy |
|------|--------|
| `AdministratorRole` | `AdministratorAccess` |
| `DevOpsRole` | `PowerUserAccess` |
| `ReadOnlyRole` | `AIDevOpsAgentReadOnlyAccess`, `AIOpsReadOnlyAccess` |
| `EC2CloudWatchRole` | `CloudWatchAgentServerPolicy`, `AmazonSSMManagedInstanceCore` |

## Security Notes

- EC2 security group allows **HTTP (80) only** — no SSH ingress
- Access EC2 via **AWS Systems Manager Session Manager**
- RDS is in **private subnets**, not publicly accessible
- RDS password is a **sensitive variable** — never commit `terraform.tfvars`
- Add `terraform.tfvars` and `*.tfstate*` to `.gitignore`

## Troubleshooting

**Plan shows many changes after import:**
- Run `terraform plan` and review each diff
- Common drift: `aws_s3_bucket_public_access_block` (new resources), RDS `password`, EC2 `ami`
- Use `lifecycle { ignore_changes = [...] }` blocks already present where appropriate

**Import fails with "resource already managed":**
- Check `terraform state list` for duplicates

**RDS password mismatch:**
- Set `db_password` in `terraform.tfvars` to the live password, or use `lifecycle { ignore_changes = [password] }` (already configured)
