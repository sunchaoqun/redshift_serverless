# General variables
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
  default     = "redshift-serverless"
}

# VPC and networking variables
variable "create_vpc" {
  description = "Whether to create a new VPC or use existing one"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "ID of existing VPC to use (required when create_vpc = false)"
  type        = string
  default     = ""
}

variable "vpc_cidr" {
  description = "CIDR block for VPC (only used when create_vpc = true)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_ids" {
  description = "IDs of existing private subnets (required when create_vpc = false)"
  type        = list(string)
  default     = []
}

variable "public_subnet_ids" {
  description = "IDs of existing public subnets (optional, not required for Redshift Serverless)"
  type        = list(string)
  default     = []
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (only used when create_vpc = true)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (only used when create_vpc = true)"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "existing_security_group_id" {
  description = "ID of existing security group to use (optional when create_vpc = false)"
  type        = string
  default     = ""
}

# Redshift Serverless variables
variable "namespace_name" {
  description = "Name of the Redshift Serverless namespace"
  type        = string
  default     = "redshift-namespace"
}

variable "workgroup_name" {
  description = "Name of the Redshift Serverless workgroup"
  type        = string
  default     = "redshift-workgroup"
}

variable "database_name" {
  description = "Name of the database in the namespace"
  type        = string
  default     = "dev"
}

variable "admin_username" {
  description = "Admin username for Redshift Serverless"
  type        = string
  default     = "admin"
}

variable "admin_password" {
  description = "Admin password for Redshift Serverless"
  type        = string
  sensitive   = true
}

variable "base_capacity" {
  description = "Base capacity for Redshift Serverless workgroup (in RPUs)"
  type        = number
  default     = 128
}

variable "max_capacity" {
  description = "Maximum capacity for Redshift Serverless workgroup (in RPUs)"
  type        = number
  default     = 512
}

variable "publicly_accessible" {
  description = "Whether the Redshift Serverless workgroup is publicly accessible"
  type        = bool
  default     = false
}

# S3 variables
variable "s3_bucket_name" {
  description = "Name of the S3 bucket for data storage"
  type        = string
  default     = "redshift-serverless-data-bucket"
}

variable "create_s3_bucket" {
  description = "Whether to create an S3 bucket for data storage"
  type        = bool
  default     = true
}

# Tags
variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
