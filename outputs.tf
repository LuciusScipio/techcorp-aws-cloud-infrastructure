output "vpc_id" {
  value = aws_vpc.main.id
}

output "alb_dns_name" {
  value = aws_lb.web_alb.dns_name
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "db_private_ip" {
  description = "The private IP address of the database server"
  value       = aws_instance.db_server.private_ip
}

output "web_private_ips" {
  value = aws_instance.web_server[*].private_ip
}