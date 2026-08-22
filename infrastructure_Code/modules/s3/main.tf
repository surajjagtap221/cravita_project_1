resource "aws_s3_bucket" "Cravita_S3_Bucket" {
  bucket = var.bucket_name
  

  tags = {
    Name = "${var.project_name}-S3-Bucket"
  }
}