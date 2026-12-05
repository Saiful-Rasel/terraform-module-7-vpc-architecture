# Security Group for the public Application Load Balancer.
resource "aws_security_group" "alb" {
  name_prefix = "${var.project_name}-${var.environment}-alb-"
  description = "Allow public HTTP traffic to the ALB"
  vpc_id      = var.vpc_id

  # Do not rely on AWS's default allow-all egress rule.
  egress = []

  revoke_rules_on_delete = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-alb-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Public users can access only the ALB over HTTP.
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  description = "Allow public HTTP traffic"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

# ALB can forward HTTP traffic only to the application security group.
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id

  description = "Allow HTTP traffic to application instances"
  from_port   = var.app_port
  to_port     = var.app_port
  ip_protocol = "tcp"
}

# Security Group for the public Bastion host.
resource "aws_security_group" "bastion" {
  name_prefix = "${var.project_name}-${var.environment}-bastion-"
  description = "Allow SSH only from the administrator IP"
  vpc_id      = var.vpc_id

  egress = []

  revoke_rules_on_delete = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-bastion-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
  security_group_id = aws_security_group.bastion.id

  description = "Allow SSH from administrator public IP"
  cidr_ipv4   = var.admin_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Bastion needs outbound connectivity for SSH connections to private instances.
resource "aws_vpc_security_group_egress_rule" "bastion_to_app_ssh" {
  security_group_id            = aws_security_group.bastion.id
  referenced_security_group_id = aws_security_group.app.id

  description = "Allow SSH from Bastion to application instances"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Security Group for private application EC2 instances.
resource "aws_security_group" "app" {
  name_prefix = "${var.project_name}-${var.environment}-app-"
  description = "Allow application traffic from ALB and SSH from Bastion"
  vpc_id      = var.vpc_id

  egress = []

  revoke_rules_on_delete = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-app-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Only the ALB can send HTTP traffic to application instances.
resource "aws_vpc_security_group_ingress_rule" "app_http_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id

  description = "Allow HTTP from ALB"
  from_port   = var.app_port
  to_port     = var.app_port
  ip_protocol = "tcp"
}

# Only the Bastion host can initiate SSH connections to application instances.
resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_bastion" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.bastion.id

  description = "Allow SSH from Bastion"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Application instances need outbound access for package updates and external services.
resource "aws_vpc_security_group_egress_rule" "app_all_outbound" {
  security_group_id = aws_security_group.app.id

  description = "Allow outbound IPv4 traffic"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

# Security Group for the private PostgreSQL database.
resource "aws_security_group" "database" {
  name_prefix = "${var.project_name}-${var.environment}-database-"
  description = "Allow PostgreSQL only from application instances"
  vpc_id      = var.vpc_id

  egress = []

  revoke_rules_on_delete = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-database-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "database_postgres_from_app" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.app.id

  description = "Allow PostgreSQL from application instances"
  from_port   = var.database_port
  to_port     = var.database_port
  ip_protocol = "tcp"
}
