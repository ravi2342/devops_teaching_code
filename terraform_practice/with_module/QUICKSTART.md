# Quick Start - Modular Terraform

Deploy EC2 infrastructure using reusable Terraform modules. Same infrastructure as `without_module`, but with better organization and reusability.

## ⚡ 5-Minute Setup

### 1. Create S3 Bucket (One-time)

```bash
aws s3 mb s3://my-terraform-state-bucket --region us-east-1
aws s3api put-bucket-versioning --bucket my-terraform-state-bucket --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket my-terraform-state-bucket --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

### 2. Update Configuration

Edit `terraform.tfvars`:
```hcl
key_name = "my-key-pair"  # Your EC2 key pair
```

Edit `providers.tf`:
```hcl
bucket = "my-terraform-state-bucket"  # Your bucket name
```

### 3. Deploy

```bash
terraform init
terraform plan
terraform apply
```

### 4. Access Instance

```bash
ssh -i my-key-pair.pem ec2-user@$(terraform output -raw instance_public_ip)
```

## 📁 File Structure

```
with_module/
├── main.tf              # Calls all modules
├── providers.tf         # AWS provider config
├── variables.tf         # Root variables
├── outputs.tf           # Root outputs
├── terraform.tfvars     # Your settings
└── modules/
    ├── vpc/             # VPC Module
    ├── security_group/  # Security Group Module
    ├── iam/             # IAM Module
    └── ec2/             # EC2 Module
```

## 🎯 Module Architecture

```
Root Module
    ├── VPC Module         (VPC, Subnets, IGW)
    ├── SG Module          (Security Groups)
    ├── IAM Module         (Roles, Policies)
    └── EC2 Module         (EC2 Instance)
```

## ✅ Key Differences from Without-Module

| Feature | With-Module | Without-Module |
|---------|---|---|
| Code Reuse | ✅ Yes | ❌ No |
| Organization | ✅ Excellent | ⚠️ All in one |
| Modules | ✅ 4 modules | ❌ None |
| File Count | 19 files | 10 files |
| Best For | Production, Teams | Learning, Demos |

## 🔍 How Modules Work

### Root Module Calls Modules

**main.tf** orchestrates everything:
```hcl
module "vpc" {
  source = "./modules/vpc"
  vpc_cidr = var.vpc_cidr
}

module "security_group" {
  source = "./modules/security_group"
  vpc_id = module.vpc.vpc_id
}

module "ec2" {
  source = "./modules/ec2"
  subnet_id = module.vpc.public_subnet_id
  security_group_id = module.security_group.security_group_id
}
```

### Each Module is Self-Contained

**modules/vpc/main.tf** only contains VPC resources:
```hcl
resource "aws_vpc" "main" { ... }
resource "aws_subnet" "public" { ... }
resource "aws_internet_gateway" "main" { ... }
```

**modules/vpc/outputs.tf** exports what others need:
```hcl
output "vpc_id" { value = aws_vpc.main.id }
output "public_subnet_id" { value = aws_subnet.public.id }
```

## 💡 Benefits for Your Demo

### Show Code Organization
```bash
# With-Module is much cleaner!
ls -la                     # 10 files only
ls -la modules/            # Organized by function
cat modules/vpc/main.tf    # Easy to understand
```

### Show Reusability
```bash
# You could easily create another environment:
module "prod_vpc" {
  source = "./modules/vpc"
  vpc_cidr = "10.1.0.0/16"
}

module "prod_ec2" {
  source = "./modules/ec2"
  subnet_id = module.prod_vpc.public_subnet_id
}
```

### Show Scalability
```bash
# Easy to add new resources:
module "database" {
  source = "./modules/rds"
  vpc_id = module.vpc.vpc_id
}

module "storage" {
  source = "./modules/s3"
}
```

## 🚀 Common Commands

```bash
# Initialize
terraform init

# Validate
terraform validate

# Plan
terraform plan

# Apply
terraform apply

# Get outputs
terraform output instance_public_ip

# Destroy
terraform destroy
```

## 📊 Demo Comparison Flow

### Show Both Approaches

```bash
# Navigate to without_module
cd ../without_module
ls -la                    # More files, flat structure
cat main.tf              # All resources in one file

# Navigate to with_module
cd ../with_module
ls -la                    # Fewer files, organized
ls -la modules/           # Separate concerns
cat main.tf              # Clean orchestration
cat modules/vpc/main.tf  # Only VPC stuff
```

## 🎯 Perfect For Demonstrating

1. **Code Organization** - Show modular structure
2. **Reusability** - Same module in multiple places
3. **Scalability** - Easy to add more modules
4. **Team Work** - Each team owns a module
5. **Testing** - Test modules independently

## 💰 Cost

**Same as without-module:**
- EC2 t3.micro: FREE (free tier)
- S3: ~$1/month
- Total: FREE to $1/month

## ❓ Common Questions

**Q: Is modular approach always better?**
A: For simple projects, no. For production with teams, absolutely yes!

**Q: Can I convert without_module to with_module?**
A: Yes! Extract resources into modules following this structure.

**Q: Can I mix modules from different places?**
A: Yes! Modules can be from local, Git, Terraform Registry, S3.

## ✨ Quick Demo Script

```bash
#!/bin/bash

cd with_module

echo "=== Modular Terraform Structure ==="
tree -L 2 modules/

echo "=== Root Module (Orchestration) ==="
cat main.tf | head -20

echo "=== Individual Module (VPC) ==="
cat modules/vpc/main.tf | head -10

echo "=== Deploy ==="
terraform init
terraform plan
terraform apply
```

## 🔗 Next Steps

1. ✅ Create S3 bucket
2. ✅ Update terraform.tfvars
3. ✅ Run `terraform init`
4. ✅ Run `terraform apply`
5. ✅ Compare with without_module folder
6. ✅ Show team how modules work!

---

**Modules = Production Ready Terraform! 🚀**
