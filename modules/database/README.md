# Database Module

Creates a private Amazon RDS PostgreSQL database.

## Features

- PostgreSQL RDS instance.
- Private DB subnet group spanning at least two AZs.
- No public accessibility.
- Database Security Group restricts inbound PostgreSQL access to App instances.
- Encrypted gp3 storage.
- Configurable instance class and storage.
- Sensitive master password input.

## Inputs

- project_name
- environment
- subnet_ids
- security_group_id
- database_name
- username
- password
- instance_class
- allocated_storage
- tags

## Outputs

- endpoint
- port
- database_name
- username
- db_instance_id
- subnet_group_name

## Security

The database is deployed in private subnets.
Only application instances can connect over PostgreSQL port 5432.

The password must be provided securely through an environment variable.
Never commit database credentials to version control.
