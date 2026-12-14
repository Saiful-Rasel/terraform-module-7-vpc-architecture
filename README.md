# Module 8 Assignment — Recreate Module 7 VPC Architecture with Terraform

## Project Overview

This project recreates a production-like three-tier AWS VPC architecture using Terraform.

The infrastructure is provisioned entirely as code using reusable local Terraform modules and an S3 remote backend. The architecture separates public, application, and database tiers across two Availability Zones to improve security, availability, and maintainability.

**Project:** Module 8 — Terraform VPC Architecture  
**Cloud Provider:** AWS  
**Region:** `ap-south-1`  
**IaC Tool:** Terraform  
**Environment:** Development  
**State Backend:** Amazon S3 with native state locking

---

## Architecture Diagram

```text
                         INTERNET
                            |
                            |
                     Internet Gateway
                            |
                +-----------+-----------+
                |                       |
          Public Subnet AZ-A       Public Subnet AZ-B
                |                       |
                +-----------+-----------+
                            |
                 Application Load Balancer
                       (Port 80)
                            |
                +-----------+-----------+
                |                       |
          Private App AZ-A         Private App AZ-B
                |                       |
          Application EC2          Application EC2
                |                       |
                +-----------+-----------+
                            |
                     Private Database
                       Subnets
                            |
                       Amazon RDS


       Bastion Host
       (Public Subnet)
             |
             | SSH
             |
       Private Application EC2


Private Application Subnets
             |
          NAT Gateway
             |
       Internet Gateway
```

### Network Design

| Tier | Availability Zone | CIDR |
|---|---|---|
| Public | AZ-A | `10.0.1.0/24` |
| Public | AZ-B | `10.0.2.0/24` |
| Application | AZ-A | `10.0.11.0/24` |
| Application | AZ-B | `10.0.12.0/24` |
| Database | AZ-A | `10.0.21.0/24` |
| Database | AZ-B | `10.0.22.0/24` |

**VPC CIDR:** `10.0.0.0/16`

The `/16` network provides sufficient private IP address space for the six `/24` subnets and future infrastructure expansion.

---

## Project Structure

```text
terraform-module-7-vpc-architecture/
│
├── bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── versions.tf
│   └── README.md
│
├── environments/
│   ├── dev.tfvars
│   ├── dev.tfvars.example
│   └── prod.tfvars.example
│
├── modules/
│   ├── vpc/
│   ├── security/
│   ├── compute/
│   ├── bastion/
│   ├── database/
│   └── alb/
│
├── screenshots/
│
├── backend.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── provider.tf
├── versions.tf
├── .gitignore
└── README.md
```

Each module contains its own:

- `main.tf` — Resource definitions
- `variables.tf` — Module inputs
- `outputs.tf` — Module outputs
- `README.md` — Module documentation

---

## Terraform Modules

| Module | Responsibility |
|---|---|
| `vpc` | VPC, subnets, Internet Gateway, NAT Gateway, route tables |
| `security` | Bastion, ALB, application and database security groups |
| `compute` | Private application EC2 instances |
| `bastion` | Public bastion host and SSH access |
| `database` | Private RDS database and DB subnet group |
| `alb` | Internet-facing ALB, target group and listener |

The root configuration connects modules using their outputs rather than hard-coded AWS resource IDs.

---

## Prerequisites

Install the following tools:

- Terraform
- AWS CLI
- Git
- An AWS account
- AWS credentials with the required IAM permissions

Verify installations:

```bash
terraform version
aws --version
git --version
```

Configure AWS credentials:

```bash
aws configure
```

Verify the active AWS identity:

```bash
aws sts get-caller-identity
```

---

## Remote State Backend

The Terraform backend is created separately using the `bootstrap/` configuration.

The S3 backend provides:

- Remote state storage
- S3 bucket versioning
- Server-side encryption
- Public access blocking
- Native S3 state locking using `use_lockfile = true`

**Backend configuration:**

- Bucket: `terraform-module-7-vpc-state-a6323dc1`
- Region: `ap-south-1`
- State key: `module-7/terraform.tfstate`

### Bootstrap

```bash
cd bootstrap

terraform init
terraform fmt -check
terraform validate

terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
```

After successful bootstrap, return to the root directory:

```bash
cd ..
```

### Initialize the Remote Backend

```bash
terraform init
```

If Terraform asks to migrate existing local state, review the prompt and confirm the migration when appropriate.

Verify the backend configuration and state before proceeding.

---

## Environment Configuration

Environment-specific configuration is stored outside reusable modules.

Development configuration:

```text
environments/dev.tfvars
```

Example configuration:

```hcl
aws_region   = "ap-south-1"
project_name = "module-7"
environment  = "dev"
owner        = "saiful"

vpc_cidr = "10.0.0.0/16"

availability_zones = [
  "ap-south-1a",
  "ap-south-1b"
]

public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

app_subnet_cidrs = [
  "10.0.11.0/24",
  "10.0.12.0/24"
]

database_subnet_cidrs = [
  "10.0.21.0/24",
  "10.0.22.0/24"
]

admin_cidr = "YOUR_PUBLIC_IPV4/32"
```

Use your own public IPv4 address with `/32` for bastion SSH access.

### Database Secret

Create a secure password:

```bash
openssl rand -hex 24
```

Store it in the ignored file:

```text
environments/dev.secrets.tfvars
```

Example:

```hcl
db_password = "REPLACE_WITH_GENERATED_PASSWORD"
```

Protect the file:

```bash
chmod 600 environments/dev.secrets.tfvars
```

Never commit this file or expose its contents.

---

## Deployment Guide

### 1. Format Terraform Files

```bash
terraform fmt -recursive
```

### 2. Validate Configuration

```bash
terraform validate
```

### 3. Review Deployment Plan

```bash
terraform plan \
  -var-file="environments/dev.tfvars" \
  -var-file="environments/dev.secrets.tfvars" \
  -out=dev.tfplan
```

Review the plan carefully before applying.

### 4. Apply Infrastructure

```bash
terraform apply dev.tfplan
```

### 5. View Outputs

```bash
terraform output
```

Sensitive outputs should be handled carefully and should not be exposed in screenshots or public documentation.

### 6. Verify Infrastructure

Check:

- VPC and six subnets
- Route tables and associations
- Security group rules
- Bastion host
- Two private application EC2 instances
- Private database
- Internet-facing ALB
- Healthy target group targets
- Application access through ALB DNS

---

## Testing and Validation

### Verify ALB Application

Open the ALB DNS name in a browser:

```text
http://YOUR_ALB_DNS_NAME
```

Refresh multiple times and verify that responses come from different application instances.

Each application page should show:

- Hostname or instance ID
- Availability Zone

### Verify Bastion Access

Connect to the bastion host using your SSH private key:

```bash
ssh -i your-key.pem ec2-user@BASTION_PUBLIC_IP
```

From the bastion, connect to a private application instance:

```bash
ssh ec2-user@PRIVATE_APP_IP
```

### Verify Direct SSH Failure

From your local machine, attempt to connect directly to the private application instance:

```bash
ssh -i your-key.pem ec2-user@PRIVATE_APP_IP
```

The direct connection should fail because the application instance is private and does not allow SSH from the public internet.

---

## Lifecycle Demonstration

The assignment requires demonstrating the full Terraform lifecycle.

### Initial Plan and Apply

```bash
terraform plan \
  -var-file="environments/dev.tfvars" \
  -var-file="environments/dev.secrets.tfvars" \
  -out=dev.tfplan

terraform apply dev.tfplan
```

### Make a Configuration Change

Make a small, safe infrastructure change through Terraform configuration, such as updating an application instance tag.

Then generate and apply a second plan:

```bash
terraform plan \
  -var-file="environments/dev.tfvars" \
  -var-file="environments/dev.secrets.tfvars" \
  -out=dev-update.tfplan

terraform apply dev-update.tfplan
```

### Destroy Infrastructure

After collecting all required screenshots and verifying the environment:

```bash
terraform plan -destroy \
  -var-file="environments/dev.tfvars" \
  -var-file="environments/dev.secrets.tfvars" \
  -out=dev-destroy.tfplan

terraform apply dev-destroy.tfplan
```

The application infrastructure should be destroyed. The S3 state backend must remain available.

Destroy the bootstrap backend only if the assignment is fully complete and the remote state is no longer needed. Keep in mind that deleting the backend removes the remote state and its recovery history.

---

## Security Design

This project follows least-privilege network access principles.

- The ALB accepts public HTTP traffic on port 80.
- The application tier accepts application traffic only from the ALB security group.
- The database tier accepts database traffic only from the application security group.
- Bastion SSH is restricted to the administrator's public IPv4 `/32`.
- Application server SSH is permitted only from the bastion security group.
- Application and database instances are deployed in private subnets.
- Database subnets have no direct internet route.
- EC2 metadata access requires IMDSv2.
- Database credentials are stored in an ignored secrets file.
- Terraform state is stored remotely with encryption and versioning.

---

## Resource Tags

Resources that support AWS tags use consistent metadata:

| Tag | Value |
|---|---|
| Project | `module-7` |
| Environment | `dev` |
| Owner | `saiful` |
| ManagedBy | `Terraform` |

---

## Required Screenshots

All screenshots should be stored in the `screenshots/` directory and embedded below.

### 1. Terraform Plan Summary

![Terraform Plan](screenshots/01-plan/terraform-plan.png)

### 2. Terraform Apply Complete

![Terraform Apply](screenshots/02-apply/terraform-apply.png)

### 3. VPC Resource Map

![VPC Resource Map](screenshots/03-vpc/vpc-resource-map.png)

### 4. Target Group — Healthy Targets

![Target Group Healthy](screenshots/04-alb/target-group-healthy.png)

### 5. Application Through ALB

![Application Through ALB](screenshots/05-application/alb-application.png)

### 6. Bastion to Private Application Server SSH

![Bastion SSH](screenshots/06-bastion/bastion-private-ssh.png)

### 7. Failed Direct SSH Attempt

![Direct SSH Failure](screenshots/07-ssh-failure/direct-ssh-failed.png)

### 8. S3 Remote State and State Lock

![S3 State](screenshots/08-remote-state/s3-state.png)

![S3 State Lock](screenshots/08-remote-state/state-lock.png)

### 9. Terraform Destroy Complete

![Terraform Destroy](screenshots/09-destroy/terraform-destroy.png)

---

## Written Question: Supporting Separate Staging and Production Environments

To support separate staging and production environments, I would reuse the same Terraform modules while keeping environment-specific configuration and state separate.

I would maintain separate variable files, such as `staging.tfvars` and `production.tfvars`, to define environment-specific values including instance types, subnet CIDRs, database settings, and scaling requirements.

Each environment would have an independent Terraform state key in the same encrypted S3 backend, or separate backend buckets if stronger isolation is required. For example, staging and production would use different state keys. This prevents one environment's Terraform operations from unintentionally modifying the other environment.

I would also use separate AWS accounts for staging and production. This provides stronger security boundaries, independent IAM permissions, and better cost tracking. GitHub Actions could deploy staging automatically after changes are merged into the development branch, while production deployment would require an approved release and manual approval.

The main trade-off is increased operational complexity and AWS cost. Separate accounts and environments require additional IAM configuration, monitoring, and maintenance. However, this approach improves security, reduces deployment risk, and makes the infrastructure more scalable and maintainable.

---

## Git Security

Before committing, verify that sensitive files are ignored.

Example `.gitignore`:

```gitignore
# Terraform working directory
.terraform/

# Terraform state files
*.tfstate
*.tfstate.*

# Terraform plan files
*.tfplan

# Secret variable files
*.secrets.tfvars

# Private keys
*.pem
*.key

# Crash logs
crash.log
crash.*.log

# Local override files
override.tf
override.tf.json
*_override.tf
*_override.tf.json
```

Never commit:

- Terraform state files
- AWS credentials
- Database passwords
- SSH private keys
- Secret variable files
- Terraform provider cache

Verify tracked files before pushing:

```bash
git status
git check-ignore environments/dev.secrets.tfvars
```

---

## Final Submission Checklist

- [ ] Four required reusable local modules are implemented.
- [ ] Every module has variables, outputs, and README.
- [ ] Terraform and AWS provider versions are pinned.
- [ ] Six subnets exist across two Availability Zones.
- [ ] Separate route tables exist for each tier.
- [ ] Security groups follow least privilege.
- [ ] Bastion SSH is restricted to the administrator IP.
- [ ] Two private application instances are running across two AZs.
- [ ] Private database is deployed.
- [ ] ALB target group reports healthy targets.
- [ ] Application is accessible through ALB DNS.
- [ ] Remote state and locking work.
- [ ] `terraform fmt -check` passes.
- [ ] `terraform validate` passes.
- [ ] Initial and second plan/apply lifecycle is demonstrated.
- [ ] All required screenshots are included.
- [ ] Written question is answered.
- [ ] No secrets, private keys, or state files are committed.
- [ ] Application infrastructure is destroyed after verification.
- [ ] Only the required remote state backend remains.

---

## Submission

**GitHub Repository:** Add your public repository URL here.

This repository contains the Terraform bootstrap configuration, reusable infrastructure modules, environment configuration examples, documentation, and assignment screenshots.


## Required Screenshots

All screenshots are stored in the `screenshots/` directory.

### 1. Terraform Plan Summary

![Terraform Plan](screenshots/01-Terraform%20Plan%20Summary.png)

### 2. Terraform Apply Complete

![Terraform Apply](screenshots/02-Terraform%20Apply%20Complete.png)

### 3. Bastion Host 
![Bastion to Private SSH](screenshots/03-baston-host.png)

### 4. Terraform Destroy Complete

![Terraform Destroy](screenshots/06-terraform-destroy.png)



### 5. Terraform state file aws s3

![Terraform Destroy](screenshots/05-s3-state-lock.png)

