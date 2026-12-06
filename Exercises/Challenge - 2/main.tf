terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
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

# Naming convention applied across all tags
locals {
  name_prefix = "${var.project}-${var.environment}"
  common_tags = {
    Project     = var.project
    Environment = var.environment
  }
}

# Latest Amazon Linux 2 AMI lookup
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Fetch available AZs to distribute subnets cleanly
data "aws_availability_zones" "available" {
  state = "available"
}

# ---------------------------------------------------------
# 1. Network Tier
# ---------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}

resource "aws_subnet" "tiers" {
  for_each = var.subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = data.aws_availability_zones.available.names[index(keys(var.subnets), each.key) % length(data.aws_availability_zones.available.names)]

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-${each.key}-subnet"
  })
}

# ---------------------------------------------------------
# 2. Fleet Tier
# ---------------------------------------------------------
resource "aws_security_group" "fleet_sg" {
  name_prefix = "${local.name_prefix}-fleet-sg-"
  description = "Dynamic ingress rules for fleet servers"
  vpc_id      = aws_vpc.main.id

  dynamic "ingress" {
    for_each = var.allowed_ports
    content {
      description = "Allow traffic on port ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-fleet-sg"
  })
}

resource "aws_instance" "fleet" {
  count = var.instance_count

  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t2.micro"
  subnet_id              = values(aws_subnet.tiers)[count.index % length(aws_subnet.tiers)].id
  vpc_security_group_ids = [aws_security_group.fleet_sg.id]

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-fleet-${count.index + 1}"
  })
}

# ---------------------------------------------------------
# 3. Optional Bastion
# ---------------------------------------------------------
resource "aws_instance" "bastion" {
  count = var.create_bastion ? 1 : 0

  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.tiers["web"].id
  vpc_security_group_ids = [aws_security_group.fleet_sg.id]

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-bastion"
  })
}
