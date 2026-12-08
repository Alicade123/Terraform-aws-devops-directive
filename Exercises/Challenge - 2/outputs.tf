output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_ids" {
  value = {
    for key, subnet in aws_subnet.subnets :
    key => subnet.id
  }
}

output "fleet_public_ips" {
  value = aws_instance.fleet[*].public_ip
}

output "bastion_public_ip" {
  value = try(aws_instance.bastion[0].public_ip, null)
}

output "security_group_id" {
  value = aws_security_group.main.id
}
