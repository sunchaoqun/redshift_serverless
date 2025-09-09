# Terraform configuration for AWS Redshift Serverless
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Data source for existing VPC (when create_vpc = false)
data "aws_vpc" "existing" {
  count = var.create_vpc ? 0 : 1
  id    = var.vpc_id
}

# VPC for Redshift Serverless (only when create_vpc = true)
resource "aws_vpc" "redshift_vpc" {
  count                = var.create_vpc ? 1 : 0
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-redshift-vpc"
  }
}

# Local value to get the VPC ID (either created or existing)
locals {
  vpc_id = var.create_vpc ? aws_vpc.redshift_vpc[0].id : data.aws_vpc.existing[0].id
}

# Internet Gateway (only when create_vpc = true)
resource "aws_internet_gateway" "redshift_igw" {
  count  = var.create_vpc ? 1 : 0
  vpc_id = local.vpc_id

  tags = {
    Name = "${var.project_name}-redshift-igw"
  }
}

# Private subnets for Redshift Serverless (only when create_vpc = true)
resource "aws_subnet" "redshift_private" {
  count             = var.create_vpc ? 2 : 0
  vpc_id            = local.vpc_id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "${var.project_name}-redshift-private-${count.index + 1}"
  }
}

# Public subnets for NAT Gateway (only when create_vpc = true)
resource "aws_subnet" "redshift_public" {
  count                   = var.create_vpc ? 2 : 0
  vpc_id                  = local.vpc_id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-redshift-public-${count.index + 1}"
  }
}

# Data source for existing private subnets (when create_vpc = false)
data "aws_subnet" "existing_private" {
  count = var.create_vpc ? 0 : length(var.private_subnet_ids)
  id    = var.private_subnet_ids[count.index]
}

# Data source for existing public subnets (when create_vpc = false)
data "aws_subnet" "existing_public" {
  count = var.create_vpc ? 0 : length(var.public_subnet_ids)
  id    = var.public_subnet_ids[count.index]
}

# Elastic IPs for NAT Gateway (only when create_vpc = true)
resource "aws_eip" "nat_eip" {
  count  = var.create_vpc ? 2 : 0
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nat-eip-${count.index + 1}"
  }
}

# NAT Gateways (only when create_vpc = true)
resource "aws_nat_gateway" "redshift_nat" {
  count         = var.create_vpc ? 2 : 0
  allocation_id = aws_eip.nat_eip[count.index].id
  subnet_id     = aws_subnet.redshift_public[count.index].id

  tags = {
    Name = "${var.project_name}-redshift-nat-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.redshift_igw]
}

# Route table for public subnets (only when create_vpc = true)
resource "aws_route_table" "redshift_public" {
  count  = var.create_vpc ? 1 : 0
  vpc_id = local.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.redshift_igw[0].id
  }

  tags = {
    Name = "${var.project_name}-redshift-public-rt"
  }
}

# Route table for private subnets (only when create_vpc = true)
resource "aws_route_table" "redshift_private" {
  count  = var.create_vpc ? 2 : 0
  vpc_id = local.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.redshift_nat[count.index].id
  }

  tags = {
    Name = "${var.project_name}-redshift-private-rt-${count.index + 1}"
  }
}

# Route table associations for public subnets (only when create_vpc = true)
resource "aws_route_table_association" "redshift_public" {
  count          = var.create_vpc ? 2 : 0
  subnet_id      = aws_subnet.redshift_public[count.index].id
  route_table_id = aws_route_table.redshift_public[0].id
}

# Route table associations for private subnets (only when create_vpc = true)
resource "aws_route_table_association" "redshift_private" {
  count          = var.create_vpc ? 2 : 0
  subnet_id      = aws_subnet.redshift_private[count.index].id
  route_table_id = aws_route_table.redshift_private[count.index].id
}

# Security group for Redshift Serverless (only when not using existing security group)
resource "aws_security_group" "redshift_sg" {
  count       = var.existing_security_group_id == "" ? 1 : 0
  name_prefix = "${var.project_name}-redshift-sg"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = var.create_vpc ? [var.vpc_cidr] : [data.aws_vpc.existing[0].cidr_block]
    description = "Redshift Serverless port"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-redshift-sg"
  }
}

# Local value to get the security group ID
locals {
  security_group_id = var.existing_security_group_id != "" ? var.existing_security_group_id : aws_security_group.redshift_sg[0].id
  subnet_ids        = var.create_vpc ? aws_subnet.redshift_private[*].id : data.aws_subnet.existing_private[*].id
}

# Redshift Serverless Workgroup
resource "aws_redshiftserverless_workgroup" "main" {
  namespace_name = aws_redshiftserverless_namespace.main.namespace_name
  workgroup_name = var.workgroup_name

  base_capacity = var.base_capacity
  max_capacity  = var.max_capacity

  security_group_ids = [local.security_group_id]
  subnet_ids         = local.subnet_ids

  publicly_accessible = var.publicly_accessible

  # Configuration parameters are optional and can be added later
  # if specific tuning is needed

  tags = {
    Name = "${var.project_name}-redshift-workgroup"
  }
}

# Redshift Serverless Namespace
resource "aws_redshiftserverless_namespace" "main" {
  namespace_name = var.namespace_name

  db_name = var.database_name

  admin_username = var.admin_username
  admin_user_password = var.admin_password

  iam_roles = [aws_iam_role.redshift_serverless_role.arn]

  tags = {
    Name = "${var.project_name}-redshift-namespace"
  }
}

# IAM role for Redshift Serverless
resource "aws_iam_role" "redshift_serverless_role" {
  name = "${var.project_name}-redshift-serverless-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift-serverless.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-redshift-serverless-role"
  }
}

# IAM policy for Redshift Serverless
resource "aws_iam_role_policy" "redshift_serverless_policy" {
  name = "${var.project_name}-redshift-serverless-policy"
  role = aws_iam_role.redshift_serverless_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::${var.s3_bucket_name}",
          "arn:aws:s3:::${var.s3_bucket_name}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "redshift-serverless:GetWorkgroup",
          "redshift-serverless:GetNamespace",
          "redshift-serverless:ListWorkgroups",
          "redshift-serverless:ListNamespaces"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = aws_iam_role.redshift_serverless_role.arn
      }
    ]
  })
}

# Note: We use custom IAM policy instead of AWS managed policy
# as AmazonRedshiftServerlessFullAccess doesn't exist

# S3 bucket for data storage (optional)
resource "aws_s3_bucket" "redshift_data" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = var.s3_bucket_name

  tags = {
    Name = "${var.project_name}-redshift-data"
  }
}

# S3 bucket versioning
resource "aws_s3_bucket_versioning" "redshift_data" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = aws_s3_bucket.redshift_data[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "redshift_data" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = aws_s3_bucket.redshift_data[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
