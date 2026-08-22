resource "aws_iam_role" "Cravita_IAM_S3_Role" {
  name = "${var.project_name}-IAM-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "Cravita_IAM_S3_FullAccess" {
  role       = aws_iam_role.Cravita_IAM_S3_Role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}