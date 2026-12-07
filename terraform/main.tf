
# Latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# EC2 monitoring instance
resource "aws_instance" "monitoring" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.monitoring_public.id
  vpc_security_group_ids = [aws_security_group.monitoring_sg.id]

  associate_public_ip_address = true

  iam_instance_profile = aws_iam_instance_profile.monitoring_profile.name

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name        = "CloudWatch-CPU-Monitoring"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}
