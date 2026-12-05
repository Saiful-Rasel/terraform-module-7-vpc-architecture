# VPC Module

Creates a reusable three-tier AWS network.

## Resources

- VPC
- Internet Gateway
- Six subnets across two Availability Zones
- One NAT Gateway
- Elastic IP
- Three separate route tables
- Route table associations

## Inputs

| Variable | Description |
|---|---|
| project_name | Project identifier |
| environment | Environment name |
| vpc_cidr | VPC CIDR |
| availability_zones | Two Availability Zones |
| public_subnet_cidrs | Public subnet CIDRs |
| app_subnet_cidrs | Application subnet CIDRs |
| database_subnet_cidrs | Database subnet CIDRs |
| tags | Common resource tags |

## Outputs

- vpc_id
- public_subnet_ids
- app_subnet_ids
- database_subnet_ids
- internet_gateway_id
- nat_gateway_id
- nat_eip
- Route table IDs

## Network Design

Public subnets use the Internet Gateway.

Application subnets use the NAT Gateway for outbound internet access.

Database subnets have no internet route.

## Cost Note

One NAT Gateway is used to reduce lab costs.
