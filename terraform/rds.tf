# =============================================================================
# RDS — MySQL Database
# =============================================================================
# Live instance: acme-db
#   Engine : MySQL 8.4.8 on db.t4g.micro
#   Endpoint: acme-db.cnuaoos2uaf8.ap-south-1.rds.amazonaws.com
#   Network : private RDS subnets only; not publicly accessible
# =============================================================================

# terraform import aws_db_subnet_group.main rds-ec2-db-subnet-group-1

resource "aws_db_subnet_group" "main" {
  name        = "rds-ec2-db-subnet-group-1"
  description = "Created from the RDS Management Console"
  subnet_ids = [
    aws_subnet.rds["ap-south-1a"].id,
    aws_subnet.rds["ap-south-1b"].id,
    aws_subnet.rds["ap-south-1c"].id,
  ]

  tags = {
    Name = "rds-ec2-db-subnet-group-1"
  }
}

# terraform import aws_db_instance.main acme-db

resource "aws_db_instance" "main" {
  identifier = var.db_instance_identifier

  engine               = "mysql"
  engine_version       = var.db_engine_version
  instance_class       = var.db_instance_class
  allocated_storage    = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage
  storage_type         = "gp2"
  storage_encrypted    = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [
    aws_security_group.rds_ec2.id,
    aws_security_group.db_console.id,
  ]

  publicly_accessible    = false
  multi_az               = false
  backup_retention_period = var.db_backup_retention_period
  copy_tags_to_snapshot  = true
  auto_minor_version_upgrade = true
  deletion_protection    = false

  skip_final_snapshot = true

  parameter_group_name = "default.mysql8.4"
  option_group_name    = "default:mysql-8-4"

  backup_window      = "21:34-22:04"
  maintenance_window = "thu:12:23-thu:12:53"

  tags = {
    Name = var.db_instance_identifier
  }

  lifecycle {
    ignore_changes = [
      password,
      snapshot_identifier,
      replicate_source_db,
    ]
  }
}
