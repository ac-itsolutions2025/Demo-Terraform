# ==============================================================================
# main.tf — staging environment
# ==============================================================================

module "vpc" {
  source = "../../modules/vpc"

  vpc_name                = var.vpc_name
  vpc_cidr                = var.vpc_cidr
  az_count                = var.az_count
  environment             = var.environment
  enable_nat_gateway      = var.enable_nat_gateway
  single_nat_gateway      = var.single_nat_gateway
  enable_ipv6             = var.enable_ipv6
  enable_flow_logs        = var.enable_flow_logs
  flow_log_retention_days = var.flow_log_retention_days
}
