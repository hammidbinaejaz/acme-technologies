# =============================================================================
# Security — Security Groups and Network ACLs
# =============================================================================

# -----------------------------------------------------------------------------
# Default Network ACL (only NACL in live VPC)
# -----------------------------------------------------------------------------
# Amazon Linux VPC uses the default NACL; no custom NACLs were created.
# terraform import aws_default_network_acl.main acl-007ed35b1e075abb0

resource "aws_default_network_acl" "main" {
  default_network_acl_id = aws_vpc.main.default_network_acl_id

  # Inbound: allow all (matches AWS default NACL)
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  # Outbound: allow all (matches AWS default NACL)
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name = "acme-prod-vpc-default-nacl"
  }

  lifecycle {
    ignore_changes = [subnet_ids]
  }
}

# -----------------------------------------------------------------------------
# Web Server Security Group — HTTP only (no SSH)
# -----------------------------------------------------------------------------
# terraform import aws_security_group.web sg-060dff59ce9b064d9

resource "aws_security_group" "web" {
  name        = "acme-web-sg"
  description = "Security group for ACME web server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "acme-web-sg"
  }
}

# terraform import aws_vpc_security_group_ingress_rule.web_http <sg-rule-id>
# After import, run: aws ec2 describe-security-group-rules --filters Name=group-id,Values=sg-060dff59ce9b064d9

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  description       = "Allow HTTP from the internet"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# terraform import aws_vpc_security_group_egress_rule.web_all <sg-rule-id>

resource "aws_vpc_security_group_egress_rule" "web_all" {
  security_group_id = aws_security_group.web.id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# -----------------------------------------------------------------------------
# EC2 → RDS connectivity (console-created RDS connection wizard groups)
# -----------------------------------------------------------------------------

# terraform import aws_security_group.ec2_rds sg-07afcf12776b07559

resource "aws_security_group" "ec2_rds" {
  name        = "ec2-rds-1"
  description = "Security group attached to instances to securely connect to acme-db. Modification could lead to connection loss."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "ec2-rds-1"
  }
}

# terraform import aws_security_group.rds_ec2 sg-074f87f9cc25fa5a6

resource "aws_security_group" "rds_ec2" {
  name        = "rds-ec2-1"
  description = "Security group attached to acme-db to allow EC2 instances with specific security groups attached to connect to the database. Modification could lead to connection loss."
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "rds-ec2-1"
  }
}

# EC2 egress to RDS
resource "aws_vpc_security_group_egress_rule" "ec2_to_rds" {
  security_group_id            = aws_security_group.ec2_rds.id
  description                  = "Rule to allow connections to acme-db from any instances this security group is attached to"
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  referenced_security_group_id = aws_security_group.rds_ec2.id
}

# RDS ingress from EC2
resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id            = aws_security_group.rds_ec2.id
  description                  = "Rule to allow connections from EC2 instances with sg-07afcf12776b07559 attached"
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  referenced_security_group_id = aws_security_group.ec2_rds.id
}

# -----------------------------------------------------------------------------
# RDS Console Security Group (additional group on acme-db)
# -----------------------------------------------------------------------------
# terraform import aws_security_group.db_console sg-0f2bdfaa5fcb6266c

resource "aws_security_group" "db_console" {
  name        = "acme-db-sg"
  description = "Created by RDS management console"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "acme-db-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "db_console_mysql" {
  security_group_id = aws_security_group.db_console.id
  description       = "MySQL access from admin IP (console-created rule)"
  ip_protocol       = "tcp"
  from_port         = 3306
  to_port           = 3306
  cidr_ipv4         = var.db_admin_cidr
}

resource "aws_vpc_security_group_egress_rule" "db_console_all" {
  security_group_id = aws_security_group.db_console.id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
