# Create a DB subnet group using private database subnets.
resource "aws_db_subnet_group" "database" {
  name        = "${var.project_name}-${var.environment}-db-subnet-group"
  description = "Private database subnet group"
  subnet_ids  = var.subnet_ids

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-db-subnet-group"
  })
}

# Create a private PostgreSQL RDS instance.
resource "aws_db_instance" "postgres" {
  identifier = "${var.project_name}-${var.environment}-postgres"

  engine         = "postgres"
  instance_class = var.instance_class

  db_name  = var.database_name
  username = var.username
  password = var.password

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.database.name
  vpc_security_group_ids = [var.security_group_id]

  # Database must never receive a public IP address.
  publicly_accessible = false

  # Cost-conscious lab configuration.
  multi_az                = false
  backup_retention_period = 0

  # Make lab teardown straightforward.
  skip_final_snapshot = true
  deletion_protection = false

  # Apply configuration changes immediately for this lab.
  apply_immediately = true

  auto_minor_version_upgrade = true

  # Enable deletion of the RDS instance when the module is destroyed.
  delete_automated_backups = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-postgres"
    Role = "database"
  })
}
