

# -----------------------------
# PROVIDER
# -----------------------------

# -----------------------------
# KEY PAIR
# -----------------------------
resource "aws_key_pair" "my_key" {
  key_name   = "terra-key-ec2"
  public_key = file("terra-key-ec2.pub")
}

# -----------------------------
# DEFAULT VPC
# -----------------------------
resource "aws_default_vpc" "default" {
}

# -----------------------------
# SECURITY GROUP
# -----------------------------
resource "aws_security_group" "my_security_group" {
  name        = "automate-security-group"
  description = "This is security group"
  vpc_id      = aws_default_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = {
    Name = "automate-security-group"
  }
}

# -----------------------------
# EC2 INSTANCE
# -----------------------------
resource "aws_instance" "my_instance" {
  ami             = "ami-0f5fcdfbd140e4ab7" # Ubuntu
  instance_type   = "t2.micro"
  key_name        = aws_key_pair.my_key.key_name
  security_groups = [aws_security_group.my_security_group.name]

  root_block_device {
    volume_size = 15
    volume_type = "gp3"
  }

  tags = {
    Name = "EC2-by-terraform"
  }
}

# -----------------------------
# OUTPUTS
# -----------------------------
output "ec2_public_ip" {
  value       = aws_instance.my_instance.public_ip
  description = "Public IP of EC2 instance"
}

output "security_group_id" {
  value       = aws_security_group.my_security_group.id
  description = "ID of security group"
}

