# Create an internet-facing Application Load Balancer.
resource "aws_lb" "application" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [var.security_group_id]
  subnets         = var.subnet_ids

  enable_deletion_protection = false
  enable_http2               = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-alb"
    Role = "load-balancer"
  })
}

# Create a target group for the private application instances.
resource "aws_lb_target_group" "application" {
  name        = "${var.project_name}-${var.environment}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = var.health_check_path
    port                = "traffic-port"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-target-group"
  })
}

# Register every application EC2 instance in the target group.
resource "aws_lb_target_group_attachment" "application" {
  # Create one attachment for each application EC2 instance.
  # count is known during planning, even when instance IDs are unknown.
  count = length(var.instance_ids)

  target_group_arn = aws_lb_target_group.application.arn
  target_id        = var.instance_ids[count.index]
  port             = 80
}

# Listen for public HTTP traffic and forward it to the target group.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.application.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.application.arn
  }
}
