terraform {
  backend "s3" {
    # S3 bucket created by the bootstrap configuration.
    bucket = "terraform-module-7-vpc-state-a6323dc1"

    # Terraform state file location inside the bucket.
    key = "module-7/terraform.tfstate"

    # AWS region where the S3 bucket exists.
    region = "ap-south-1"

    # Encrypt Terraform state at rest.
    encrypt = true

    # Enable native S3 state locking.
    use_lockfile = true
  }
}
