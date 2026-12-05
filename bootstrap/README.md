# Terraform Bootstrap

This configuration creates the S3 infrastructure required
for Terraform remote state management.

## Resources

- S3 bucket
- S3 versioning
- S3 server-side encryption
- S3 public access block
- HTTPS-only bucket policy

## Usage

Initialize:

    terraform init

Validate:

    terraform validate

Plan:

    terraform plan

Apply:

    terraform apply

Destroy:

    terraform destroy

## Important

Bootstrap uses local Terraform state.

The S3 bucket is managed separately from the main infrastructure.

The bucket uses force_destroy for complete lab cleanup.
Destroy the main infrastructure before destroying this backend.
