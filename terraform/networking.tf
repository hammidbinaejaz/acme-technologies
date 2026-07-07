# =============================================================================
# Networking — VPC, subnets, gateways, route tables, VPC endpoints
# =============================================================================
# Live VPC: vpc-06e912d2bc6e1644f (acme-prod-vpc-vpc) — 10.0.0.0/16
#
# FUTURE: Amazon CloudFront
# ---------------------------------------------------------------------------
# CloudFront was not deployed (account verification blocked). When ready:
#   1. Create an aws_cloudfront_distribution in a new cloudfront.tf file.
#   2. Set origin to the EC2 public IP or (preferred) an ALB in public subnets.
#   3. Use aws_cloudfront_origin_access_control if serving private S3 assets.
#   4. Add Route 53 alias record — see outputs.tf.
# =============================================================================

# -----------------------------------------------------------------------------
# VPC
# -----------------------------------------------------------------------------
# terraform import aws_vpc.main vpc-06e912d2bc6e1644f

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "acme-prod-vpc-vpc"
  }
}

# -----------------------------------------------------------------------------
# Internet Gateway
# -----------------------------------------------------------------------------
# terraform import aws_internet_gateway.main igw-0c159335f552407bc

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "acme-prod-vpc-igw"
  }
}

# -----------------------------------------------------------------------------
# Public Subnets (2 AZs)
# -----------------------------------------------------------------------------
# terraform import aws_subnet.public["ap-south-1a"] subnet-0be7abcf5ff657447
# terraform import aws_subnet.public["ap-south-1b"] subnet-022bb19b588ebd445

resource "aws_subnet" "public" {
  for_each = var.public_subnet_cidrs

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = false # live config; EC2 uses associate_public_ip_address

  tags = {
    Name = "acme-prod-vpc-subnet-public${each.key == "ap-south-1a" ? "1" : "2"}-${each.key}"
  }
}

# -----------------------------------------------------------------------------
# Application Private Subnets (2 AZs)
# -----------------------------------------------------------------------------
# terraform import aws_subnet.private["ap-south-1a"] subnet-09a09df39bf3c0d02
# terraform import aws_subnet.private["ap-south-1b"] subnet-0fccceb455740f86f

resource "aws_subnet" "private" {
  for_each = var.private_subnet_cidrs

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = {
    Name = "acme-prod-vpc-subnet-private${each.key == "ap-south-1a" ? "1" : "2"}-${each.key}"
  }
}

# -----------------------------------------------------------------------------
# RDS Private Subnets (3 AZs — RDS subnet group requirement)
# -----------------------------------------------------------------------------
# terraform import aws_subnet.rds["ap-south-1a"] subnet-0a5985a5de14030a9
# terraform import aws_subnet.rds["ap-south-1b"] subnet-02f1fd7358121ef9b
# terraform import aws_subnet.rds["ap-south-1c"] subnet-02e22093a111ae2f3

resource "aws_subnet" "rds" {
  for_each = var.rds_subnet_cidrs

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = {
    Name = "RDS-Pvt-subnet-${each.key == "ap-south-1a" ? "1" : each.key == "ap-south-1b" ? "3" : "2"}"
  }
}

# -----------------------------------------------------------------------------
# Public Route Table
# -----------------------------------------------------------------------------
# terraform import aws_route_table.public rtb-0f7dc0276daab4954

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "acme-prod-vpc-rtb-public"
  }
}

# terraform import aws_route_table_association.public["ap-south-1a"] subnet-0be7abcf5ff657447/rtb-0f7dc0276daab4954
# terraform import aws_route_table_association.public["ap-south-1b"] subnet-022bb19b588ebd445/rtb-0f7dc0276daab4954

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# -----------------------------------------------------------------------------
# Application Private Route Tables (one per AZ, with S3 VPC endpoint route)
# -----------------------------------------------------------------------------
# terraform import aws_route_table.private["ap-south-1a"] rtb-0bf0e3ba70d12375f
# terraform import aws_route_table.private["ap-south-1b"] rtb-0cbc1d241869d2d33

resource "aws_route_table" "private" {
  for_each = var.private_subnet_cidrs

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "acme-prod-vpc-rtb-private${each.key == "ap-south-1a" ? "1" : "2"}-${each.key}"
  }
}

# terraform import aws_route_table_association.private["ap-south-1a"] subnet-09a09df39bf3c0d02/rtb-0bf0e3ba70d12375f
# terraform import aws_route_table_association.private["ap-south-1b"] subnet-0fccceb455740f86f/rtb-0cbc1d241869d2d33

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}

# -----------------------------------------------------------------------------
# RDS Private Route Table (shared across 3 RDS subnets)
# -----------------------------------------------------------------------------
# terraform import aws_route_table.rds rtb-057625c4e42755d60

resource "aws_route_table" "rds" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "RDS-Pvt-rt"
  }
}

# terraform import aws_route_table_association.rds["ap-south-1a"] subnet-0a5985a5de14030a9/rtb-057625c4e42755d60
# terraform import aws_route_table_association.rds["ap-south-1b"] subnet-02f1fd7358121ef9b/rtb-057625c4e42755d60
# terraform import aws_route_table_association.rds["ap-south-1c"] subnet-02e22093a111ae2f3/rtb-057625c4e42755d60

resource "aws_route_table_association" "rds" {
  for_each = aws_subnet.rds

  subnet_id      = each.value.id
  route_table_id = aws_route_table.rds.id
}

# -----------------------------------------------------------------------------
# Main (default) Route Table
# -----------------------------------------------------------------------------
# terraform import aws_default_route_table.main rtb-0c697b6235d3d20e6

resource "aws_default_route_table" "main" {
  default_route_table_id = aws_vpc.main.default_route_table_id

  tags = {
    Name = "acme-prod-vpc-rtb-default"
  }
}

# -----------------------------------------------------------------------------
# S3 Gateway VPC Endpoint (private subnet S3 access)
# -----------------------------------------------------------------------------
# terraform import aws_vpc_endpoint.s3 vpce-043021fad660b766f

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = [
    aws_route_table.private["ap-south-1a"].id,
    aws_route_table.private["ap-south-1b"].id,
  ]

  tags = {
    Name = "acme-prod-vpc-vpce-s3"
  }
}
