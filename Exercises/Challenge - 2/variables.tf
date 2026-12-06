variable "region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name used for resource naming"
  type        = string
  default     = "fleet-demo"
}

variable "environment" {
  description = "Deployment environment (dev, staging, or prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, or prod."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnets" {
  description = "Map of subnet names to CIDR blocks"
  type        = map(string)
  default = {
    web = "10.0.1.0/24"
    app = "10.0.2.0/24"
  }
}

variable "instance_count" {
  description = "Number of fleet EC2 instances to launch"
  type        = number
  default     = 2
}

variable "allowed_ports" {
  description = "List of ingress ports for the fleet security group"
  type        = list(number)
  default     = [22, 80, 443]
}

variable "create_bastion" {
  description = "Whether to create an optional bastion host"
  type        = bool
  default     = false
}