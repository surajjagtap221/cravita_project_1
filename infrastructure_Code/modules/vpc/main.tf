# VPC - Cravita_VPC
resource "aws_vpc" "Cravita_VPC" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "${var.project_name}-vpc"
  }
}
# Public Subnet 1 
resource "aws_subnet" "Cravita_Public_Subnet_1" {
  vpc_id                  = aws_vpc.Cravita_VPC.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-Public-Subnet-1"
  }
}

# Public Subnet 2
resource "aws_subnet" "Cravita_Public_Subnet_2" {
  vpc_id                  = aws_vpc.Cravita_VPC.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-Public-Subnet-2"
  }
}

resource "aws_subnet" "Cravita_Private_Subnet_1" {
  vpc_id            = aws_vpc.Cravita_VPC.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "${var.project_name}-Private-Subnet-1"
  }
}

resource "aws_subnet" "Cravita_Private_Subnet_2" {
  vpc_id            = aws_vpc.Cravita_VPC.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "${var.project_name}-Private-Subnet-2"
  }
}

resource "aws_internet_gateway" "Cravita_IGW" {
  vpc_id = aws_vpc.Cravita_VPC.id

  tags = {
    Name = "${var.project_name}-IGW"
  }
}

resource "aws_nat_gateway" "Cravita_NAT_GW" {
  allocation_id = aws_eip.Cravita_EIP.id
  subnet_id     = aws_subnet.Cravita_Public_Subnet_1.id
  tags = {
    Name = "${var.project_name}-NAT-GW"
  }
}

resource "aws_eip" "Cravita_EIP" {
  tags = {
    Name = "${var.project_name}-EIP"
  }
}

resource "aws_route_table" "Cravita_Public_RT" {
  vpc_id = aws_vpc.Cravita_VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Cravita_IGW.id
  }

  tags = {
    Name = "${var.project_name}-Public-RT"
  }
}

resource "aws_route_table" "Cravita_Private_RT" {
  vpc_id = aws_vpc.Cravita_VPC.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.Cravita_NAT_GW.id
  }

  tags = {
    Name = "${var.project_name}-Private-RT"
  }
}

resource "aws_route_table_association" "Cravita_Public_RT_Assoc_1" {
  subnet_id      = aws_subnet.Cravita_Public_Subnet_1.id
  route_table_id = aws_route_table.Cravita_Public_RT.id
}
resource "aws_route_table_association" "Cravita_Public_RT_Assoc_2" {
  subnet_id      = aws_subnet.Cravita_Public_Subnet_2.id
  route_table_id = aws_route_table.Cravita_Public_RT.id
}
resource "aws_route_table_association" "Cravita_Private_RT_Assoc_1" {
  subnet_id      = aws_subnet.Cravita_Private_Subnet_1.id
  route_table_id = aws_route_table.Cravita_Private_RT.id
}
resource "aws_route_table_association" "Cravita_Private_RT_Assoc_2" {
  subnet_id      = aws_subnet.Cravita_Private_Subnet_2.id
  route_table_id = aws_route_table.Cravita_Private_RT.id
}