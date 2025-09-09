# AWS Redshift Serverless Terraform Configuration

这个Terraform配置用于创建AWS Redshift Serverless集群，包括必要的网络基础设施、安全组、IAM角色和S3存储桶。

## 功能特性

- **完整的网络基础设施**: VPC、子网、NAT网关、路由表
- **灵活的VPC配置**: 支持创建新VPC或使用现有VPC
- **安全配置**: 安全组、IAM角色和策略
- **Redshift Serverless**: 命名空间和工作组配置
- **S3集成**: 可选的数据存储桶
- **灵活配置**: 通过变量文件自定义所有参数

## 架构图

```
┌─────────────────────────────────────────────────────────────┐
│                        VPC (10.0.0.0/16)                    │
│                                                             │
│  ┌─────────────────┐              ┌─────────────────┐       │
│  │  Public Subnet  │              │  Public Subnet  │       │
│  │   (10.0.10.0/24)│              │  (10.0.20.0/24) │       │
│  │                 │              │                 │       │
│  │   NAT Gateway   │              │   NAT Gateway   │       │
│  └─────────────────┘              └─────────────────┘       │
│           │                                │                │
│  ┌─────────────────┐              ┌─────────────────┐       │
│  │ Private Subnet  │              │ Private Subnet  │       │
│  │  (10.0.1.0/24)  │              │  (10.0.2.0/24)  │       │
│  │                 │              │                 │       │
│  │ Redshift Serverless Workgroup  │                 │       │
│  └─────────────────┘              └─────────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

## 文件结构

```
.
├── main.tf                    # 主要Terraform配置
├── variables.tf               # 变量定义
├── outputs.tf                 # 输出定义
├── terraform.tfvars.example   # 变量值示例文件
└── README.md                  # 说明文档
```

## 前置要求

1. **Terraform**: 版本 >= 1.0
2. **AWS CLI**: 配置了适当的凭据
3. **AWS权限**: 需要以下权限：
   - EC2 (VPC、子网、安全组)
   - Redshift Serverless
   - IAM (角色和策略)
   - S3 (存储桶)

## 快速开始

### 1. 克隆或下载配置

```bash
git clone <repository-url>
cd redshift_serverless
```

### 2. 配置变量

复制示例变量文件并修改：

```bash
cp terraform.tfvars.example terraform.tfvars
```

编辑 `terraform.tfvars` 文件，设置你的配置：

```hcl
# 基本配置
aws_region = "us-west-2"
project_name = "my-redshift-serverless"

# VPC配置 - 选择其中一种方式
# 方式1：创建新VPC
create_vpc = true
vpc_cidr = "10.0.0.0/16"
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
public_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]

# 方式2：使用现有VPC
# create_vpc = false
# vpc_id = "vpc-12345678"
# private_subnet_ids = ["subnet-12345678", "subnet-87654321"]

# 管理员密码 (请使用强密码)
admin_password = "YourSecurePassword123!"

# 其他配置...
```

### 3. 初始化Terraform

```bash
terraform init
```

### 4. 查看计划

```bash
terraform plan
```

### 5. 应用配置

```bash
terraform apply
```

## 配置说明

### 主要变量

| 变量名 | 描述 | 默认值 | 必需 |
|--------|------|--------|------|
| `aws_region` | AWS区域 | `us-west-2` | 否 |
| `project_name` | 项目名称 | `redshift-serverless` | 否 |
| `admin_password` | 管理员密码 | - | 是 |
| `base_capacity` | 基础容量(RPUs) | `128` | 否 |
| `max_capacity` | 最大容量(RPUs) | `512` | 否 |
| `publicly_accessible` | 是否公开访问 | `false` | 否 |

### VPC配置选项

#### 选项1：创建新VPC（推荐用于新项目）
```hcl
create_vpc = true
vpc_cidr = "10.0.0.0/16"
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
public_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
```

#### 选项2：使用现有VPC（推荐用于现有环境）
```hcl
create_vpc = false
vpc_id = "vpc-12345678"
private_subnet_ids = ["subnet-12345678", "subnet-87654321"]
existing_security_group_id = "sg-12345678"  # 可选
```

### 网络配置

#### 创建新VPC时
- **VPC CIDR**: `10.0.0.0/16`
- **私有子网**: `10.0.1.0/24`, `10.0.2.0/24`
- **公有子网**: `10.0.10.0/24`, `10.0.20.0/24`
- **安全组**: 自动创建，允许端口5439的入站流量

#### 使用现有VPC时
- **VPC**: 使用指定的现有VPC
- **私有子网**: 使用指定的现有私有子网
- **安全组**: 使用现有安全组或自动创建新的

### Redshift Serverless配置

- **命名空间**: 包含数据库和用户配置
- **工作组**: 定义计算资源和网络配置
- **IAM角色**: 用于访问S3和其他AWS服务

## 连接Redshift Serverless

部署完成后，你可以使用以下信息连接：

```bash
# 获取连接信息
terraform output connection_info

# 使用psql连接
psql -h <endpoint> -p <port> -U <username> -d <database>
```

## 输出信息

Terraform会输出以下重要信息：

- VPC和子网ID
- 安全组ID
- Redshift Serverless端点信息
- IAM角色ARN
- S3存储桶信息（如果创建）

## 安全注意事项

1. **密码安全**: 使用强密码并定期轮换
2. **网络安全**: 默认配置为私有访问，根据需要调整
3. **IAM权限**: 遵循最小权限原则
4. **加密**: S3存储桶默认启用加密

## 成本优化

1. **容量配置**: 根据实际需求调整base_capacity和max_capacity
2. **自动暂停**: Redshift Serverless会在不使用时自动暂停
3. **监控使用**: 使用CloudWatch监控RPU使用情况

## 故障排除

### 常见问题

1. **权限错误**: 确保AWS凭据有足够权限
2. **网络问题**: 检查安全组和子网配置
3. **密码问题**: 确保密码符合AWS要求
4. **VPC配置冲突**: 确保`create_vpc`设置与提供的VPC参数一致
   - `create_vpc = true`时，不要提供`vpc_id`、`private_subnet_ids`等现有VPC参数
   - `create_vpc = false`时，必须提供`vpc_id`和`private_subnet_ids`
5. **安全组不存在**: 使用现有VPC时，确保`existing_security_group_id`在指定VPC中存在

### 调试命令

```bash
# 查看详细计划
terraform plan -detailed-exitcode

# 查看状态
terraform show

# 查看特定资源
terraform state list
terraform state show <resource_name>
```

## 清理资源

删除所有创建的资源：

```bash
terraform destroy
```

## 支持

如有问题，请检查：
1. Terraform版本兼容性
2. AWS CLI配置
3. 网络和安全组设置
4. IAM权限配置

## 许可证

MIT License
