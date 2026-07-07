# =============================================================================
# EC2 — Application Server
# =============================================================================
# Live instance: i-0e5d717fbad842b24 (acme-app-server)
#   AMI    : ami-0d351f1b760a30161 (Amazon Linux 2023)
#   Type   : t3.micro
#   Subnet : subnet-0be7abcf5ff657447 (public1, ap-south-1a)
#   Access : HTTP via nginx; SSH removed; Session Manager via SSM
#   Stack  : nginx, Node.js, PM2 (configured on-instance, not via user_data)
# =============================================================================

# terraform import aws_instance.app i-0e5d717fbad842b24

resource "aws_instance" "app" {
  ami                    = var.ec2_ami_id
  instance_type          = var.ec2_instance_type
  subnet_id              = aws_subnet.public["ap-south-1a"].id
  vpc_security_group_ids = [
    aws_security_group.web.id,
    aws_security_group.ec2_rds.id,
  ]
  iam_instance_profile = aws_iam_instance_profile.ec2_cloudwatch.name
  key_name             = var.ec2_key_name

  # Instance has a public IP despite subnet map_public_ip_on_launch = false
  associate_public_ip_address = true

  # IMDSv2 required (matches live metadata options)
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_size           = var.ec2_root_volume_size
    volume_type           = "gp2"
    delete_on_termination = true
    encrypted             = false
  }

  monitoring = false

  tags = {
    Name = "acme-app-server"
  }

  lifecycle {
    ignore_changes = [
      ami,
      user_data,
      user_data_base64,
    ]
  }
}

# -----------------------------------------------------------------------------
# Application endpoints (configured on-instance):
#   GET /        → Landing page
#   GET /api     → REST API
#   GET /health  → Health check
#   GET /db      → MySQL connectivity test
# -----------------------------------------------------------------------------
