provider "aws" {
  region = var.region
}

# ----------------------
# Networking Resources
# ----------------------

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags       = { Name = "tf-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags                    = { Name = "tf-public-subnet" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route { cidr_block = "0.0.0.0/0"; gateway_id = aws_internet_gateway.igw.id }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ----------------------
# Security Groups
# ----------------------

# Allow public http to backend
resource "aws_security_group" "flask_sg" {
  name        = "flask-sg"
  description = "Allow HTTP to Flask"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.flask_port
    to_port     = var.flask_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.public_ssh_cidr]
  }

  egress { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

# Allow public http to frontend
resource "aws_security_group" "express_sg" {
  name        = "express-sg"
  description = "Allow HTTP to Express"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.express_port
    to_port     = var.express_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.public_ssh_cidr]
  }

  # Allow frontend to call backend
  ingress {
    from_port       = var.flask_port
    to_port         = var.flask_port
    protocol        = "tcp"
    security_groups = [aws_security_group.flask_sg.id]
  }

  egress { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

# ----------------------
# Key Pair (optional)
# ----------------------

resource "aws_key_pair" "deployer" {
  key_name   = var.key_name
  public_key = file("~/.ssh/id_rsa.pub")
}

# ----------------------
# EC2 Instances
# ----------------------

# Flask backend instance
resource "aws_instance" "flask" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public.id
  key_name      = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.flask_sg.id]
  user_data = file("${path.module}/backend_user_data.sh")
  
  tags = { Name = "Flask-Backend" }
}

# Express frontend instance
resource "aws_instance" "express" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public.id
  key_name      = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.express_sg.id]
  user_data = file("${path.module}/frontend_user_data.sh")

  tags = { Name = "Express-Frontend" }
}

# ----------------------
# Required AMI Lookup
# ----------------------

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]        # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}