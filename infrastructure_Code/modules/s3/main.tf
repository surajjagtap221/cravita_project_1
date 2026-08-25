resource "aws_s3_bucket" "Cravita_S3_Bucket" {
  bucket = var.bucket_name

  tags = {
    Name = "${var.project_name}-S3-Bucket"
  }
}

# Allow ACLs on the bucket
resource "aws_s3_bucket_ownership_controls" "Cravita_S3_Ownership" {
  bucket = aws_s3_bucket.Cravita_S3_Bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Disable all Block Public Access settings
resource "aws_s3_bucket_public_access_block" "Cravita_S3_Public_Access" {
  bucket = aws_s3_bucket.Cravita_S3_Bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Enable public-read ACL
resource "aws_s3_bucket_acl" "Cravita_S3_ACL" {
  bucket = aws_s3_bucket.Cravita_S3_Bucket.id

  acl = "public-read"

  depends_on = [
    aws_s3_bucket_ownership_controls.Cravita_S3_Ownership,
    aws_s3_bucket_public_access_block.Cravita_S3_Public_Access
  ]
}
resource "aws_s3_bucket_policy" "Cravita_S3_Public_Read" {
  bucket = aws_s3_bucket.Cravita_S3_Bucket.id

  depends_on = [
    aws_s3_bucket_public_access_block.Cravita_S3_Public_Access
  ]

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "PublicReadAllObjects"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "s3:GetObject"
        ]

        Resource = "${aws_s3_bucket.Cravita_S3_Bucket.arn}/*"
      }
    ]
  })
}