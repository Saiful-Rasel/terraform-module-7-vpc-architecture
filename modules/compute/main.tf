# Find the latest Amazon Linux 2023 AMI for this AWS region.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create one private application EC2 instance per subnet.
resource "aws_instance" "app" {
  count = length(var.subnet_ids)

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_ids[count.index]
  vpc_security_group_ids = [var.security_group_id]
  key_name               = var.key_name

  # Do not assign a public IP to private application instances.
  associate_public_ip_address = false

  # Bootstrap Nginx and publish instance-specific information.
  user_data = templatefile("${path.module}/user_data.sh", {
    APP_NAME = var.project_name
  })

  # Replace instances if their bootstrap configuration changes.
  user_data_replace_on_change = true

  # Require IMDSv2 for metadata access.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-app-${count.index + 1}"
    Role = "application"
  })
}
