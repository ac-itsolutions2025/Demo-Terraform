aws_region  = "us-east-1"
vpc_name    = "acit-dev-vpc"
vpc_cidr    = "10.0.0.0/16"
az_count    = 2
environment = "dev"

enable_nat_gateway = true
single_nat_gateway = true

enable_ipv6 = true

enable_flow_logs        = true
flow_log_retention_days = 7
