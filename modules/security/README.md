# Security Module

Creates four reusable AWS Security Groups.

## Security Groups

- ALB: Allows public HTTP traffic on port 80.
- Bastion: Allows SSH only from the administrator's public IPv4 /32.
- App: Allows HTTP from ALB and SSH from Bastion.
- Database: Allows PostgreSQL traffic only from App instances.

## Inputs

- project_name
- environment
- vpc_id
- admin_cidr
- app_port
- database_port
- tags

## Outputs

- alb_security_group_id
- bastion_security_group_id
- app_security_group_id
- database_security_group_id

## Security Design

No public SSH access is allowed to application or database instances.
The database does not accept connections directly from the Internet.
