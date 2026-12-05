# Bastion Module

Creates a public Amazon Linux 2023 EC2 instance.

## Features

- Deploys into a public subnet.
- Uses a dedicated Bastion Security Group.
- Imports an existing SSH public key.
- Requires IMDSv2.
- Uses an encrypted gp3 root volume.
- Does not store the private SSH key in Terraform.

## Inputs

- project_name
- environment
- subnet_id
- security_group_id
- instance_type
- ssh_public_key_path
- tags

## Outputs

- instance_id
- public_ip
- private_ip
- key_name

## Access

SSH access is restricted by the Bastion Security Group.
Private application instances are accessed through this Bastion host.
