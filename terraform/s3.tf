resource "aws_s3_bucket" "artifacts" {
  # checkov:skip=CKV_AWS_18:Access logging skipped for this demo
  # checkov:skip=CKV_AWS_144:Cross-region replication not needed for a demo
  # checkov:skip=CKV_AWS_145:SSE-S3 (AES256) used instead of KMS to avoid KMS cost
  # checkov:skip=CKV2_AWS_61:Lifecycle rules not needed for a demo
  # checkov:skip=CKV2_AWS_62:Event notifications not needed for a demo
  bucket = "${var.project_name}-artifacts-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket                  = aws_s3_bucket.artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
