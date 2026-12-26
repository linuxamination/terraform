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
  description = "The AWS region to create resources in."
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "The VPC ID where the target group will be created."
}

variable "target_group_name" {
  type        = string
  description = "Name of the target group."
  default     = "app-target-group"
}

variable "port" {
  type        = number
  description = "Port on which targets receive traffic."
  default     = 80
}

variable "protocol" {
  type        = string
  description = "Protocol to use for routing traffic to the targets."
  default     = "HTTP"
}

variable "health_check_path" {
  type        = string
  description = "Destination for health check requests."
  default     = "/healthz"
}

resource "aws_lb_target_group" "main" {
  name        = var.target_group_name
  port        = var.port
  protocol    = var.protocol
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    enabled             = true
    interval            = 30
    path                = var.health_check_path
    port                = "traffic-port"
    protocol            = var.protocol
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
    matcher             = "200"
  }

  tags = {
    Name        = var.target_group_name
    Environment = "Production"
  }
}

output "target_group_arn" {
  description = "The ARN of the Target Group."
  value       = aws_lb_target_group.main.arn
}

output "target_group_name" {
  description = "The name of the Target Group."
  value       = aws_lb_target_group.main.name
}
