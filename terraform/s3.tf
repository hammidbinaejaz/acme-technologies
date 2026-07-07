# =============================================================================
# S3 — Object Storage
# =============================================================================
# Three buckets in ap-south-1:
#   acme-assets-applications  — application assets
#   acme-backup-files         — backup files
#   acme-uploads-customer     — customer uploads
#
# All buckets: versioning enabled, SSE-S3 (AES256), 60-day noncurrent lifecycle
# =============================================================================

# -----------------------------------------------------------------------------
# acme-assets-applications
# -----------------------------------------------------------------------------
# terraform import aws_s3_bucket.assets acme-assets-applications
# terraform import aws_s3_bucket_versioning.assets acme-assets-applications
# terraform import aws_s3_bucket_server_side_encryption_configuration.assets acme-assets-applications
# terraform import aws_s3_bucket_lifecycle_configuration.assets acme-assets-applications

resource "aws_s3_bucket" "assets" {
  bucket = var.s3_bucket_names.assets

  tags = {
    Name = var.s3_bucket_names.assets
  }
}

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    id     = "assets-old-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.s3_noncurrent_version_expiration_days
    }
  }
}

# -----------------------------------------------------------------------------
# acme-backup-files
# -----------------------------------------------------------------------------
# terraform import aws_s3_bucket.backups acme-backup-files
# terraform import aws_s3_bucket_versioning.backups acme-backup-files
# terraform import aws_s3_bucket_server_side_encryption_configuration.backups acme-backup-files
# terraform import aws_s3_bucket_lifecycle_configuration.backups acme-backup-files

resource "aws_s3_bucket" "backups" {
  bucket = var.s3_bucket_names.backups

  tags = {
    Name = var.s3_bucket_names.backups
  }
}

resource "aws_s3_bucket_versioning" "backups" {
  bucket = aws_s3_bucket.backups.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    id     = "customer-upload-cleanup"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.s3_noncurrent_version_expiration_days
    }
  }
}

# -----------------------------------------------------------------------------
# acme-uploads-customer
# -----------------------------------------------------------------------------
# terraform import aws_s3_bucket.uploads acme-uploads-customer
# terraform import aws_s3_bucket_versioning.uploads acme-uploads-customer
# terraform import aws_s3_bucket_server_side_encryption_configuration.uploads acme-uploads-customer
# terraform import aws_s3_bucket_lifecycle_configuration.uploads acme-uploads-customer

resource "aws_s3_bucket" "uploads" {
  bucket = var.s3_bucket_names.uploads

  tags = {
    Name = var.s3_bucket_names.uploads
  }
}

resource "aws_s3_bucket_versioning" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  rule {
    id     = "backup-retention"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.s3_noncurrent_version_expiration_days
    }
  }
}

# Block public access on all buckets (security best practice)
resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "backups" {
  bucket = aws_s3_bucket.backups.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
