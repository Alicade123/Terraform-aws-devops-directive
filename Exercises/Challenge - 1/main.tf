
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  endpoints {
    ec2 = "https://127.0.0.1:9297"
    s3  = "https://127.0.0.1:9297"
    iam = "https://127.0.0.1:9297"
  }

  # AWS Emulator configuration
  s3_force_path_style         = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}

# Look up the latest Amazon Linux 2 AMI
data "aws_ami" "available" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


# 1. Create the IAM Role for EC2
resource "aws_iam_role" "ec2_role" {
  name = "TerraformEC2Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# 2. Create the Instance Profile and attach the Role
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "TerraformEC2Profile"
  role = aws_iam_role.ec2_role.name
}

# EC2 instance
resource "aws_instance" "example" {
  ami                  = data.aws_ami.available.id
  instance_type        = var.instance_type
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  availability_zone    = var.aws_availability_zone
  tags = {
    Name        = "${var.project_name}-ec2"
    Environment = var.environment
  }
}

# S3 bucket with an automatically generated unique suffix
resource "aws_s3_bucket" "example" {
  bucket_prefix = "${var.project_name}-"

  tags = {
    Name        = "${var.project_name}-s3"
    Environment = var.environment
  }
}

# Outputs
output "ec2_instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.example.public_ip
}

output "s3_bucket_name" {
  description = "Name of the created S3 bucket"
  value       = aws_s3_bucket.example.bucket
}
