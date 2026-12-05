# ALB Module

Creates an internet-facing AWS Application Load Balancer.

## Features

- Internet-facing Application Load Balancer.
- Deploys across public subnets.
- Uses a dedicated ALB Security Group.
- HTTP listener on port 80.
- HTTP target group for private application instances.
- Registers all supplied application EC2 instances.
- Configurable health check path and application port.

## Inputs

- project_name
- environment
- vpc_id
- subnet_ids
- security_group_id
- instance_ids
- app_port
- health_check_path
- tags

## Outputs

- load_balancer_arn
- dns_name
- zone_id
- target_group_arn
- listener_arn

## Traffic Flow

Internet -> ALB -> Target Group -> Private Application EC2 instances
