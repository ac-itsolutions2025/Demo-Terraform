# ==============================================================================
# outputs.tf
# Exported values after apply
# ==============================================================================

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.this.cidr_block
}

output "vpc_arn" {
  description = "ARN of the VPC"
  value       = aws_vpc.this.arn
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "public_subnet_cidrs" {
  description = "CIDR blocks of the public subnets"
  value       = aws_subnet.public[*].cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "private_subnet_cidrs" {
  description = "CIDR blocks of the private subnets"
  value       = aws_subnet.private[*].cidr_block
}

output "availability_zones" {
  description = "Availability Zones used by the VPC"
  value       = local.azs
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.this.id
}

output "nat_gateway_ids" {
  description = "IDs of the NAT Gateways"
  value       = aws_nat_gateway.this[*].id
}

output "nat_gateway_public_ips" {
  description = "Public IPs attached to NAT Gateways"
  value       = aws_eip.nat[*].public_ip
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_ids" {
  description = "ID of the private route table"
  value       = [aws_route_table.private.id]
}

output "database_subnet_ids" {
  description = "IDs of the database subnets"
  value       = aws_subnet.database[*].id
}

output "database_subnet_cidrs" {
  description = "CIDR blocks of the database subnets"
  value       = aws_subnet.database[*].cidr_block
}

output "database_subnet_ipv6_cidrs" {
  description = "IPv6 CIDR blocks of the database subnets"
  value       = var.enable_ipv6 ? aws_subnet.database[*].ipv6_cidr_block : []
}

output "database_route_table_id" {
  description = "ID of the database route table"
  value       = aws_route_table.database.id
}

output "flow_log_group_name" {
  description = "Name of the CloudWatch Log Group for VPC Flow Logs"
  value       = var.enable_flow_logs ? aws_cloudwatch_log_group.flow_log[0].name : null
}

output "vpc_ipv6_cidr" {
  description = "IPv6 CIDR block assigned to the VPC"
  value       = var.enable_ipv6 ? aws_vpc.this.ipv6_cidr_block : null
}

output "public_subnet_ipv6_cidrs" {
  description = "IPv6 CIDR blocks of the public subnets"
  value       = var.enable_ipv6 ? aws_subnet.public[*].ipv6_cidr_block : []
}

output "private_subnet_ipv6_cidrs" {
  description = "IPv6 CIDR blocks of the private subnets"
  value       = var.enable_ipv6 ? aws_subnet.private[*].ipv6_cidr_block : []
}
