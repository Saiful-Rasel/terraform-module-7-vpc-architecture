# Compute Module

Creates two private Amazon Linux 2023 application EC2 instances.

## Features

- One instance per private application subnet.
- Deploys across two Availability Zones.
- No public IP addresses.
- Uses an application Security Group.
- Uses an existing EC2 Key Pair.
- Installs and starts Nginx through user_data.
- Displays hostname, instance ID, and Availability Zone.
- Encrypted gp3 root volumes.
- Requires IMDSv2.

## Inputs

- project_name
- environment
- subnet_ids
- security_group_id
- instance_type
- key_name
- app_port
- tags

## Outputs

- instance_ids
- private_ips
- availability_zones
- instance_names

## Network Access

HTTP traffic is accepted from the ALB Security Group.
SSH traffic is accepted from the Bastion Security Group only.
