terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "AWS region for resources"
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "production"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where the RDS instance will be deployed"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "List of private subnet IDs for the RDS subnet group"
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "List of security group IDs allowed to connect to PostgreSQL"
  default     = []
}

variable "db_name" {
  type        = string
  description = "Name of the default database to create"
  default     = "appdb"
}

variable "db_username" {
  type        = string
  description = "Master username for the database"
  default     = "dbadmin"
}

variable "db_password" {
  type        = string
  description = "Master password for the database"
  sensitive   = true
}

variable "instance_class" {
  type        = string
  description = "RDS instance class"
  default     = "db.t3.medium"
}

resource "aws_db_subnet_group" "postgresql" {
  name        = "${var.environment}-postgres-subnet-group"
  subnet_ids  = var.private_subnet_ids
  description = "Private subnet group for PostgreSQL RDS instance"

  tags = {
    Name        = "${var.environment}-postgres-subnet-group"
    Environment = var.environment
  }
}

resource "aws_security_group" "postgresql" {
  name        = "${var.environment}-postgres-rds-sg"
  description = "Security group for PostgreSQL RDS instance"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.environment}-postgres-rds-sg"
    Environment = var.environment
  }
}

resource "aws_security_group_rule" "postgres_ingress" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = aws_security_group.postgresql.id
  source_security_group_id = var.allowed_security_group_ids[0]
  description              = "Allow PostgreSQL traffic from allowed security groups"
  count                    = length(var.allowed_security_group_ids) > 0 ? length(var.allowed_security_group_ids) : 0
}

resource "aws_db_instance" "postgresql" {
  identifier             = "${var.environment}-postgres-instance"
  engine                 = "postgres"
  engine_version         = "15.4"
  instance_class         = var.instance_class
  allocated_storage      = 20
  max_allocated_storage  = 100
  storage_type           = "gp3"
  storage_encrypted      = true

  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  port                   = 5432

  db_subnet_group_name   = aws_db_subnet_group.postgresql.name
  vpc_security_group_ids = [aws_security_group.postgresql.id]

  multi_az               = true
  publicly_accessible    = false
  skip_final_snapshot    = false
  final_snapshot_identifier = "${var.environment}-postgres-final-snapshot-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "Sun:04:30-Sun:05:30"

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection = true

  tags = {
    Name        = "${var.environment}-postgres-instance"
    Environment = var.environment
  }
}

output "rds_endpoint" {
  description = "The connection endpoint for the PostgreSQL instance"
  value       = aws_db_instance.postgresql.endpoint
}

output "rds_address" {
  description = "The hostname of the PostgreSQL instance"
  value       = aws_db_instance.postgresql.address
}

output "rds_port" {
  description = "The database port"
  value       = aws_db_instance.postgresql.port
}
