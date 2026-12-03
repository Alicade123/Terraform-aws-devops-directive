
variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "us-east-1"
}

variable "aws_availability_zone" {
  description = "The AWS availability zone to deploy resources in"
  type        = string
  default     = "us-east-1a"
}

variable "project_name" {
  description = "The name of the project"
  type        = string
  default     = "exercise-challenge-1"
}

variable "environment" {
  description = "The environment for the deployment"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "The type of EC2 instance to create"
  type        = string
  default     = "t2.micro"
}

variable "iam_instance_profile" {
  description = "Optional IAM instance profile name for the EC2 instance"
  type        = string
  default     = null
}