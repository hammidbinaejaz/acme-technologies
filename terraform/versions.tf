# =============================================================================
# ACME Technologies — Terraform Infrastructure
# =============================================================================
# Region : ap-south-1 (Mumbai)
# Account: 792612172631
#
# This project codifies infrastructure that was originally deployed manually
# through the AWS Console. Use `terraform import` to adopt existing resources
# without creating duplicates.
#
# Discovered live resource IDs (July 2026):
#   VPC          : vpc-06e912d2bc6e1644f  (10.0.0.0/16 — acme-prod-vpc-vpc)
#   EC2          : i-0e5d717fbad842b24   (t3.micro — acme-app-server)
#   RDS          : acme-db                (db.t4g.micro — MySQL 8.4)
#   IGW          : igw-0c159335f552407bc
#   S3 VPCe      : vpce-043021fad660b766f (S3 gateway endpoint)
#
# Deployment workflow:
#   1. cp terraform.tfvars.example terraform.tfvars  # fill in secrets
#   2. terraform init
#   3. terraform plan
#   4. Run the import commands documented in each .tf file
#   5. terraform plan   # expect zero or minimal drift
#   6. terraform apply  # only if drift corrections are needed
#
# NOT implemented (per project requirements):
#   - Amazon CloudFront  → see networking.tf comments
#   - Amazon Route 53    → see outputs.tf comments
# =============================================================================

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }

  # Uncomment and configure remote state before team/production use.
  #
  # backend "s3" {
  #   bucket         = "acme-terraform-state"
  #   key            = "acme-prod/terraform.tfstate"
  #   region         = "ap-south-1"
  #   encrypt        = true
  #   dynamodb_table = "acme-terraform-locks"
  # }
}
