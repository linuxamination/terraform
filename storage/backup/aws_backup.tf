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

variable "backup_vault_name" {
  type        = string
  description = "Name of the AWS Backup vault."
  default     = "daily-ebs-backup-vault"
}

variable "backup_plan_name" {
  type        = string
  description = "Name of the AWS Backup plan."
  default     = "daily-ebs-backup-plan"
}

variable "iam_role_name" {
  type        = string
  description = "Name of the IAM role for AWS Backup."
  default     = "aws-backup-service-role"
}

variable "tag_key" {
  type        = string
  description = "Tag key used to identify resources for backup."
  default     = "Backup"
}

variable "tag_value" {
  type        = string
  description = "Tag value used to identify resources for backup."
  default     = "Daily"
}

resource "aws_iam_role" "backup" {
  name = var.iam_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

resource "aws_backup_vault" "this" {
  name        = var.backup_vault_name
  kms_key_arn = null
}

resource "aws_backup_plan" "this" {
  name = var.backup_plan_name

  rule {
    rule_name         = "daily_ebs_backup_rule"
    target_vault_name = aws_backup_vault.this.name
    schedule          = "cron(0 5 ? * * *)"

    lifecycle {
      delete_after = 30
    }
  }
}

resource "aws_backup_selection" "this" {
  iam_role_arn = aws_iam_role.backup.arn
  name         = "daily-ebs-backup-selection"
  plan_id      = aws_backup_plan.this.id

  selection_tag {
    type  = "STRINGEQUALS"
    key   = var.tag_key
    value = var.tag_value
  }
}

output "backup_vault_arn" {
  description = "The ARN of the backup vault."
  value       = aws_backup_vault.this.arn
}

output "backup_plan_id" {
  description = "The ID of the backup plan."
  value       = aws_backup_plan.this.id
}
