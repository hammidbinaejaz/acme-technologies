# =============================================================================
# Input Variables
# =============================================================================

# -----------------------------------------------------------------------------
# General
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region where all ACME infrastructure is deployed."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used in resource naming and default tags."
  type        = string
  default     = "acme"
}

variable "environment" {
  description = "Deployment environment label."
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the ACME VPC (matches live: 10.0.0.0/16)."
  type        = string
  default     = "10.0.0.0/16"
}

# -----------------------------------------------------------------------------
# Networking — subnet CIDRs (match live console deployment)
# -----------------------------------------------------------------------------

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks keyed by AZ suffix."
  type        = map(string)
  default = {
    "ap-south-1a" = "10.0.0.0/20"
    "ap-south-1b" = "10.0.16.0/20"
  }
}

variable "private_subnet_cidrs" {
  description = "Application private subnet CIDR blocks keyed by AZ."
  type        = map(string)
  default = {
    "ap-south-1a" = "10.0.128.0/20"
    "ap-south-1b" = "10.0.144.0/20"
  }
}

variable "rds_subnet_cidrs" {
  description = "RDS-dedicated private subnet CIDR blocks keyed by AZ."
  type        = map(string)
  default = {
    "ap-south-1a" = "10.0.32.0/25"
    "ap-south-1b" = "10.0.33.0/25"
    "ap-south-1c" = "10.0.32.128/25"
  }
}

# -----------------------------------------------------------------------------
# EC2
# -----------------------------------------------------------------------------

variable "ec2_instance_type" {
  description = "EC2 instance type for the application server."
  type        = string
  default     = "t3.micro"
}

variable "ec2_ami_id" {
  description = "AMI ID for Amazon Linux 2023 (live: ami-0d351f1b760a30161)."
  type        = string
  default     = "ami-0d351f1b760a30161"
}

variable "ec2_key_name" {
  description = "EC2 key pair name (retained on instance; SSH ingress is not open in the security group)."
  type        = string
  default     = "acme-key"
}

variable "ec2_root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 8
}

# -----------------------------------------------------------------------------
# RDS
# -----------------------------------------------------------------------------

variable "db_instance_identifier" {
  description = "RDS instance identifier."
  type        = string
  default     = "acme-db"
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_engine_version" {
  description = "MySQL engine version."
  type        = string
  default     = "8.4.8"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GiB."
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum storage autoscaling limit in GiB."
  type        = number
  default     = 1000
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "acmedb"
}

variable "db_username" {
  description = "RDS master username."
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "RDS master password. Set in terraform.tfvars — never commit."
  type        = string
  sensitive   = true
}

variable "db_backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 1
}

variable "db_admin_cidr" {
  description = "Optional admin CIDR allowed on acme-db-sg (live console rule)."
  type        = string
  default     = "223.228.165.168/32"
}

# -----------------------------------------------------------------------------
# S3
# -----------------------------------------------------------------------------

variable "s3_bucket_names" {
  description = "S3 bucket names deployed in the account."
  type        = map(string)
  default = {
    assets   = "acme-assets-applications"
    backups  = "acme-backup-files"
    uploads  = "acme-uploads-customer"
  }
}

variable "s3_noncurrent_version_expiration_days" {
  description = "Days before noncurrent object versions expire (lifecycle policy)."
  type        = number
  default     = 60
}

# -----------------------------------------------------------------------------
# Monitoring & Alerting
# -----------------------------------------------------------------------------

variable "sns_alert_email" {
  description = "Email address subscribed to the acme-alerts SNS topic."
  type        = string
  default     = "hamidlone08@gmail.com"
}

variable "cloudwatch_log_retention_days" {
  description = "CloudWatch Logs retention in days."
  type        = number
  default     = 30
}

variable "alarm_cpu_threshold" {
  description = "High CPU alarm threshold percentage."
  type        = number
  default     = 80
}

variable "alarm_disk_threshold" {
  description = "Low disk space alarm threshold percentage (CWAgent metric)."
  type        = number
  default     = 80
}

# -----------------------------------------------------------------------------
# CloudWatch Agent disk metric dimensions (from live LowDiskSpaceAlarm)
# -----------------------------------------------------------------------------

variable "cwagent_disk_dimensions" {
  description = "Dimensions for the CWAgent disk_used_percent alarm."
  type        = map(string)
  default = {
    path   = "/"
    device = "nvme0n1p1"
    fstype = "xfs"
  }
}
