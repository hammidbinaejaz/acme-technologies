# =============================================================================
# IAM — Roles and Instance Profile
# =============================================================================
# Live roles discovered in account 792612172631:
#   AdministratorRole  → AdministratorAccess
#   DevOpsRole         → PowerUserAccess
#   ReadOnlyRole       → AIDevOpsAgentReadOnlyAccess + AIOpsReadOnlyAccess
#   EC2CloudWatchRole  → CloudWatchAgentServerPolicy + AmazonSSMManagedInstanceCore
# =============================================================================

locals {
  ec2_trust_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# -----------------------------------------------------------------------------
# AdministratorRole
# -----------------------------------------------------------------------------
# terraform import aws_iam_role.administrator AdministratorRole
# terraform import aws_iam_role_policy_attachment.administrator AdministratorRole/arn:aws:iam::aws:policy/AdministratorAccess

resource "aws_iam_role" "administrator" {
  name               = "AdministratorRole"
  assume_role_policy = local.ec2_trust_policy
  description        = "Full administrator access role"
}

resource "aws_iam_role_policy_attachment" "administrator" {
  role       = aws_iam_role.administrator.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# -----------------------------------------------------------------------------
# DevOpsRole
# -----------------------------------------------------------------------------
# terraform import aws_iam_role.devops DevOpsRole
# terraform import aws_iam_role_policy_attachment.devops DevOpsRole/arn:aws:iam::aws:policy/PowerUserAccess

resource "aws_iam_role" "devops" {
  name               = "DevOpsRole"
  assume_role_policy = local.ec2_trust_policy
  description        = "DevOps power user role"
}

resource "aws_iam_role_policy_attachment" "devops" {
  role       = aws_iam_role.devops.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

# -----------------------------------------------------------------------------
# ReadOnlyRole
# -----------------------------------------------------------------------------
# terraform import aws_iam_role.readonly ReadOnlyRole
# terraform import aws_iam_role_policy_attachment.readonly_ai_devops ReadOnlyRole/arn:aws:iam::aws:policy/AIDevOpsAgentReadOnlyAccess
# terraform import aws_iam_role_policy_attachment.readonly_ai_ops ReadOnlyRole/arn:aws:iam::aws:policy/AIOpsReadOnlyAccess

resource "aws_iam_role" "readonly" {
  name               = "ReadOnlyRole"
  assume_role_policy = local.ec2_trust_policy
  description        = "Read-only access role"
}

resource "aws_iam_role_policy_attachment" "readonly_ai_devops" {
  role       = aws_iam_role.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/AIDevOpsAgentReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "readonly_ai_ops" {
  role       = aws_iam_role.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/AIOpsReadOnlyAccess"
}

# -----------------------------------------------------------------------------
# EC2CloudWatchRole — attached to the application EC2 instance
# Enables: CloudWatch Agent metrics/logs + Systems Manager Session Manager
# -----------------------------------------------------------------------------
# terraform import aws_iam_role.ec2_cloudwatch EC2CloudWatchRole
# terraform import aws_iam_role_policy_attachment.ec2_cloudwatch_agent EC2CloudWatchRole/arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy
# terraform import aws_iam_role_policy_attachment.ec2_cloudwatch_ssm EC2CloudWatchRole/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
# terraform import aws_iam_instance_profile.ec2_cloudwatch EC2CloudWatchRole

resource "aws_iam_role" "ec2_cloudwatch" {
  name               = "EC2CloudWatchRole"
  assume_role_policy = local.ec2_trust_policy
  description        = "EC2 instance role for CloudWatch Agent and SSM Session Manager"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_agent" {
  role       = aws_iam_role.ec2_cloudwatch.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_ssm" {
  role       = aws_iam_role.ec2_cloudwatch.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_cloudwatch" {
  name = "EC2CloudWatchRole"
  role = aws_iam_role.ec2_cloudwatch.name
}
