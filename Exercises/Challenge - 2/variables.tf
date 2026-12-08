
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name"
  type        = string
  default     = "terraform-challenge-2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "subnets" {
  description = "Subnet names and their CIDR blocks"
  type        = map(string)

  default = {
    web = "10.0.1.0/24"
    app = "10.0.2.0/24"
  }

  validation {
    condition     = length(var.subnets) > 0
    error_message = "At least one subnet must be configured."
  }
}

variable "instance_count" {
  description = "Number of EC2 instances in the fleet"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 1
    error_message = "Instance count must be at least 1."
  }
}

variable "ingress_ports" {
  description = "Ports allowed through the security group"
  type        = list(number)
  default     = [22, 80, 443]
}

variable "create_bastion" {
  description = "Whether to create an additional bastion instance"
  type        = bool
  default     = false
}
