aws_region  = "us-east-1"
project     = "terraform-challenge-2"
environment = "dev"

instance_count = 2

subnets = {
  web = "10.0.1.0/24"
  app = "10.0.2.0/24"
}

ingress_ports = [22, 80, 443]

create_bastion = false
