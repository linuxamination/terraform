terraform {
  required_version = ">= 1.0.0"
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
  description = "The AWS region to deploy resources into."
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Prefix to use for naming the DB subnet group and associated resources."
  default     = "main"
}

variable "vpc_id" {
  type        = string
  description = "The VPC ID where the private subnets reside."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "List of private subnet IDs to include in the DB subnet group."
}

resource "aws_db_subnet_group" "main" {
  name        = "${var.name_prefix}-db-subnet-group"
  description = "Database subnet group across private zones"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${var.name_prefix}-db-subnet-group"
  }
}

output "db_subnet_group_name" {
  value       = aws_db_subnet_group.main.name
  description = "The name of the DB subnet group."
}

output "db_subnet_group_arn" {
  value       = aws_db_subnet_group.main.arn
  description = "The ARN of the DB subnet group."
}
