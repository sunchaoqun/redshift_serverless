# VPC outputs
output "vpc_id" {
  description = "ID of the VPC (created or existing)"
  value       = var.create_vpc ? aws_vpc.redshift_vpc[0].id : data.aws_vpc.existing[0].id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = var.create_vpc ? aws_vpc.redshift_vpc[0].cidr_block : data.aws_vpc.existing[0].cidr_block
}

# Subnet outputs
output "private_subnet_ids" {
  description = "IDs of the private subnets (created or existing)"
  value       = var.create_vpc ? aws_subnet.redshift_private[*].id : data.aws_subnet.existing_private[*].id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (created or existing)"
  value       = var.create_vpc ? aws_subnet.redshift_public[*].id : data.aws_subnet.existing_public[*].id
}

# Security group outputs
output "security_group_id" {
  description = "ID of the Redshift security group (created or existing)"
  value       = var.existing_security_group_id != "" ? var.existing_security_group_id : aws_security_group.redshift_sg[0].id
}

# Redshift Serverless outputs
output "namespace_name" {
  description = "Name of the Redshift Serverless namespace"
  value       = aws_redshiftserverless_namespace.main.namespace_name
}

output "namespace_arn" {
  description = "ARN of the Redshift Serverless namespace"
  value       = aws_redshiftserverless_namespace.main.arn
}

output "workgroup_name" {
  description = "Name of the Redshift Serverless workgroup"
  value       = aws_redshiftserverless_workgroup.main.workgroup_name
}

output "workgroup_arn" {
  description = "ARN of the Redshift Serverless workgroup"
  value       = aws_redshiftserverless_workgroup.main.arn
}

output "endpoint_address" {
  description = "Endpoint address of the Redshift Serverless workgroup"
  value       = aws_redshiftserverless_workgroup.main.endpoint[0].address
}

output "endpoint_port" {
  description = "Port of the Redshift Serverless workgroup"
  value       = aws_redshiftserverless_workgroup.main.endpoint[0].port
}

output "database_name" {
  description = "Name of the database"
  value       = aws_redshiftserverless_namespace.main.db_name
}

output "admin_username" {
  description = "Admin username for Redshift Serverless"
  value       = aws_redshiftserverless_namespace.main.admin_username
  sensitive   = true
}

# IAM role outputs
output "redshift_serverless_role_arn" {
  description = "ARN of the IAM role for Redshift Serverless"
  value       = aws_iam_role.redshift_serverless_role.arn
}

# S3 bucket outputs
output "s3_bucket_id" {
  description = "ID of the S3 bucket (if created)"
  value       = var.create_s3_bucket ? aws_s3_bucket.redshift_data[0].id : null
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket (if created)"
  value       = var.create_s3_bucket ? aws_s3_bucket.redshift_data[0].arn : null
}

# Connection information
output "connection_info" {
  description = "Connection information for Redshift Serverless"
  value = {
    endpoint = aws_redshiftserverless_workgroup.main.endpoint[0].address
    port     = aws_redshiftserverless_workgroup.main.endpoint[0].port
    database = aws_redshiftserverless_namespace.main.db_name
    username = aws_redshiftserverless_namespace.main.admin_username
  }
  sensitive = true
}
