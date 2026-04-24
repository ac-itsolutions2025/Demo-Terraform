# ACIT VPC Terraform Module

A reusable Terraform module that provisions a production-ready AWS VPC with public, application, and database subnet tiers across multiple environments.

---

## Project Structure

```
modules/
  vpc/
    main.tf         # VPC, subnets, gateways, route tables, flow logs
    variables.tf    # Module input variables
    outputs.tf      # Module outputs
envs/
  dev/
    main.tf         # Calls the VPC module
    providers.tf    # AWS provider and Terraform version config
    variables.tf    # Environment-level variable declarations
    outputs.tf      # Surfaces module outputs
    dev.tfvars      # Dev environment values
  staging/
    ...
    staging.tfvars
  prod/
    ...
    prod.tfvars
```

---

## Environments

| Environment | VPC CIDR | AZs | NAT Gateways | Flow Log Retention |
|-------------|----------|-----|--------------|--------------------|
| dev | 10.0.0.0/16 | 2 | 1 (single) | 7 days |
| staging | 10.5.0.0/16 | 2 | 1 (single) | 30 days |
| prod | 10.10.0.0/16 | 3 | 3 (per AZ) | 90 days |

---

## Subnet Layout

Each environment provisions three subnet tiers per Availability Zone:

| Tier | Naming | CIDR Offset | Route Table | Internet Access |
|------|--------|-------------|-------------|-----------------|
| Public | `ACIT-WEB-1A`, `ACIT-WEB-1B` | `.0`, `.1` | `ACIT-WEB-RT` | Direct via IGW |
| Application | `ACIT-APP-1A`, `ACIT-APP-1B` | `.10`, `.11` | `ACIT-APP-RT` | Outbound via NAT |
| Database | `ACIT-DB-1A`, `ACIT-DB-1B` | `.20`, `.21` | `ACIT-DB-RT` | None (isolated) |

Prod adds a third AZ: `ACIT-WEB-1C`, `ACIT-APP-1C`, `ACIT-DB-1C`.

---

## Route Tables

- `ACIT-WEB-RT` — shared across all public subnets, routes `0.0.0.0/0` and `::/0` to the Internet Gateway
- `ACIT-APP-RT` — shared across all app subnets, routes `0.0.0.0/0` to the NAT Gateway
- `ACIT-DB-RT` — shared across all database subnets, no routes (fully isolated)

---

## How the AZ Naming Works

```hcl
locals {
  azs         = slice(data.aws_availability_zones.available.names, 0, var.az_count)
  az_suffixes = [for az in slice(data.aws_availability_zones.available.names, 0, var.az_count) : upper(substr(az, length(az) - 2, 2))]
}
```

**`azs`** — slices the full list of available AZs in the region down to the number you need.

Example with `az_count = 2` in `us-east-1`:
```
["us-east-1a", "us-east-1b"]
```

**`az_suffixes`** — loops over each AZ name and extracts the last 2 characters, uppercased.

For `"us-east-1a"`:
- `length("us-east-1a")` = `10`
- `substr("us-east-1a", 8, 2)` = `"1a"`
- `upper("1a")` = `"1A"`

Result: `["1A", "1B"]`

These are used for subnet and route table naming:
```hcl
Name = "ACIT-WEB-${local.az_suffixes[count.index]}"  # → ACIT-WEB-1A
```

This is fully dynamic — works in any AWS region without any changes.

---

## IPv6

All environments have IPv6 enabled (`enable_ipv6 = true`). AWS automatically assigns a `/56` CIDR block to the VPC, and each subnet gets a `/64` slice of that block. You cannot choose the IPv6 CIDR — it is allocated from Amazon's pool.

Public subnets also get a `::/0` route to the Internet Gateway for IPv6 traffic.

---

## NAT Gateway

Controlled by two variables:

| Variable | Description |
|----------|-------------|
| `enable_nat_gateway` | Whether to create a NAT Gateway at all |
| `single_nat_gateway` | `true` = one shared NAT (cheaper), `false` = one per AZ (highly available) |

Dev and staging use a single NAT to save cost. Prod uses one per AZ for high availability.

---

## VPC Flow Logs

When `enable_flow_logs = true`, the module creates:
- A CloudWatch Log Group at `/aws/vpc/<vpc_name>/flow-logs`
- An IAM role and policy granting the VPC Flow Logs service permission to write logs
- A Flow Log resource capturing `ALL` traffic

Retention is configurable via `flow_log_retention_days` and must be a valid CloudWatch value (e.g. 7, 14, 30, 60, 90, 365).

---

## Deploying an Environment

```bash
cd envs/dev
terraform init
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

```bash
cd envs/staging
terraform init
terraform plan -var-file="staging.tfvars"
terraform apply -var-file="staging.tfvars"
```

```bash
cd envs/prod
terraform init
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

---

## Module Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `vpc_name` | string | `custom-vpc` | Name for the VPC and resource tagging |
| `vpc_cidr` | string | `10.0.0.0/16` | CIDR block for the VPC |
| `az_count` | number | `3` | Number of AZs to use (2–6) |
| `environment` | string | `dev` | Environment name: dev, staging, or prod |
| `enable_nat_gateway` | bool | `true` | Create a NAT Gateway for private subnets |
| `single_nat_gateway` | bool | `true` | Use one NAT Gateway vs one per AZ |
| `enable_ipv6` | bool | `false` | Assign AWS-provided IPv6 CIDR to VPC and subnets |
| `enable_flow_logs` | bool | `true` | Enable VPC Flow Logs to CloudWatch |
| `flow_log_retention_days` | number | `30` | CloudWatch log retention in days |

---

## Module Outputs

| Output | Description |
|--------|-------------|
| `vpc_id` | VPC ID |
| `vpc_cidr` | VPC IPv4 CIDR |
| `vpc_ipv6_cidr` | VPC IPv6 CIDR (if enabled) |
| `public_subnet_ids` | IDs of WEB subnets |
| `private_subnet_ids` | IDs of APP subnets |
| `database_subnet_ids` | IDs of DB subnets |
| `nat_gateway_ids` | NAT Gateway IDs |
| `internet_gateway_id` | Internet Gateway ID |
| `flow_log_group_name` | CloudWatch Log Group name for flow logs |
