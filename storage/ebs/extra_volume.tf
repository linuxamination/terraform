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
  description = "The AWS region to deploy the EBS volume in."
  default     = "us-east-1"
}

variable "availability_zone" {
  type        = string
  description = "The Availability Zone in which to create the EBS volume."
  default     = "us-east-1a"
}

variable "volume_size" {
  type        = number
  description = "The size of the EBS volume in GiB."
  default     = 50
}

variable "volume_type" {
  type        = string
  description = "The type of EBS volume."
  default     = "gp3"
}

variable "kms_key_id" {
  type        = string
  description = "The ARN of the KMS key to use for encryption. If not specified, the default AWS managed key for EBS is used."
  default     = null
}

variable "volume_tags" {
  type        = map(string)
  description = "A map of tags to assign to the EBS volume."
  default = {
    Name        = "persistent-data-volume"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

resource "aws_ebs_volume" "persistent" {
  availability_zone = var.availability_zone
  size              = var.volume_size
  type              = var.volume_type
  encrypted         = true
  kms_key_id        = var.kms_key_id

  tags = var.volume_tags
}

output "volume_id" {
  description = "The ID of the encrypted EBS volume."
  value       = aws_ebs_volume.persistent.id
}

output "volume_arn" {
  description = "The ARN of the encrypted EBS volume."
  value       = aws_ebs_volume.persistent.arn
}
