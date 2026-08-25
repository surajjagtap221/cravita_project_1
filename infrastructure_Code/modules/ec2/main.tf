resource "aws_iam_instance_profile" "Cravita_EC2_Profile" {
  name = "${var.project_name}-EC2-Instance-Profile"
  role = var.Cravita_IAM_S3_Role_Name
}

resource "aws_instance" "Bastion_Host" {
  ami                    = "ami-0b6d9d3d33ba97d99" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type          = "t3.micro"
  key_name               = "cravita-key"
  subnet_id              = var.public_subnet_1_id
  vpc_security_group_ids = [aws_security_group.Cravita_Bastion_SG.id]

  tags = {
    Name = "${var.project_name}-Bastion-Host"
  }
}

resource "aws_instance" "Private_Instance" {
  ami                    = "ami-0b6d9d3d33ba97d99" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type          = "t3.micro"
  key_name               = "cravita-key"
  subnet_id              = var.private_subnet_1_id
  vpc_security_group_ids = [aws_security_group.Cravita_Private_SG.id]
  iam_instance_profile   = aws_iam_instance_profile.Cravita_EC2_Profile.name

  tags = {
    Name = "${var.project_name}-Private-Instance"
  }
}

resource "aws_security_group" "Cravita_Bastion_SG" {
  name        = "${var.project_name}-Bastion-SG"
  description = "Security group for Bastion Host"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-Bastion-SG"
  }
}

resource "aws_security_group" "Cravita_Private_SG" {
  name        = "${var.project_name}-Private-SG"
  description = "Security group for Private Instance"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-Private-SG"
  }
}