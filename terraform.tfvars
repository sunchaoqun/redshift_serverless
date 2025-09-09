# AWS Configuration
aws_region = "us-west-2"

# Project Configuration
project_name = "my-redshift-serverless"

# VPC Configuration
create_vpc = true
vpc_cidr = "10.0.0.0/16"
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
public_subnet_cidrs   = ["10.0.10.0/24", "10.0.20.0/24"]

# vpc_id = "vpc-09a2985fe13bc4e9c"
# private_subnet_ids = ["subnet-0cf9e67cfa2f6dd58", "subnet-04cdb7bf2ceacf198"]
# existing_security_group_id = "sg-0833275bc5d96cd3a"  # 可选

# Redshift Serverless Configuration
namespace_name = "my-redshift-namespace"
workgroup_name = "my-redshift-workgroup"
database_name  = "analytics"
admin_username = "admin"

# IMPORTANT: Set a strong password for production use
admin_password = "Aws123456!"

# Capacity Configuration
base_capacity = 128  # Minimum RPUs
max_capacity  = 512  # Maximum RPUs

# Network Configuration
publicly_accessible = false  # Set to true if you need public access

# S3 Configuration
s3_bucket_name    = "my-redshift-data-bucket-billysun"
create_s3_bucket  = true

# Additional Tags
tags = {
  Environment = "dev"
  Project     = "analytics"
  Owner       = "data-team"
}
