# Quick Start Guide

This Terraform configuration deploys an EC2 instance with complete networking infrastructure on AWS.

## 📋 Prerequisites

1. **AWS Account** - Active AWS account with credentials configured
2. **Terraform** - Version 1.0 or higher
   ```bash
   terraform --version
   ```
3. **AWS CLI** - For verifying infrastructure
   ```bash
   aws --version
   aws configure  # Configure credentials
   ```
4. **EC2 Key Pair** - For SSH access to instance
   ```bash
   # Create a key pair (if you don't have one)
   aws ec2 create-key-pair --key-name my-key-pair --query 'KeyMaterial' --output text > my-key-pair.pem
   chmod 400 my-key-pair.pem
   ```

---

## 🚀 Quick Start (5 minutes)

### Step 1: Create S3 Bucket for State

This is **ONE-TIME SETUP** to store Terraform state securely in AWS.

```bash
# Create bucket
aws s3 mb s3://my-terraform-state-bucket --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket my-terraform-state-bucket \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Block public access
aws s3api put-public-access-block \
  --bucket my-terraform-state-bucket \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

### Step 2: Update Configuration

Edit `terraform.tfvars` with your values:

```hcl
aws_region       = "us-east-1"
environment      = "dev"
project_name     = "myapp"
key_name         = "my-key-pair"           # Your EC2 key pair name
instance_type    = "t3.micro"              # Free tier eligible
```

### Step 3: Update providers.tf

Change the bucket name in `providers.tf`:

```hcl
backend "s3" {
  bucket  = "my-terraform-state-bucket"    # CHANGE THIS!
  key     = "ec2-deployment/terraform.tfstate"
  region  = "us-east-1"
  encrypt = true
}
```

### Step 4: Initialize Terraform

```bash
terraform init
```

### Step 5: Plan Infrastructure

```bash
terraform plan -out=tfplan
```

### Step 6: Apply Configuration

```bash
terraform apply tfplan
```

### Step 7: Access Your Instance

```bash
# Get the public IP
INSTANCE_IP=$(terraform output -raw instance_public_ip)

# SSH into instance
ssh -i my-key-pair.pem ec2-user@$INSTANCE_IP
```

---

## 📁 File Structure

```
without_module/
├── providers.tf          # AWS provider & S3 backend config
├── main.tf               # EC2 instance resource
├── vpc.tf                # VPC, subnets, internet gateway
├── security_groups.tf    # Security group & rules
├── iam.tf                # IAM roles & policies
├── variables.tf          # Variable definitions
├── outputs.tf            # Output values
├── terraform.tfvars      # Your configuration values
└── README.md             # Full documentation
```

---

## 🔧 Common Commands

```bash
# Initialize working directory
terraform init

# Validate configuration
terraform validate

# Show execution plan
terraform plan

# Apply changes
terraform apply

# View current state
terraform state list
terraform state show aws_instance.web_server

# Destroy infrastructure
terraform destroy

# Get outputs
terraform output
terraform output instance_public_ip
```

---

## 📊 Architecture

```
┌─────────────────────────────────────────┐
│         AWS Account                     │
│  ┌──────────────────────────────────┐   │
│  │  VPC (10.0.0.0/16)              │   │
│  │  ┌──────────────────────────┐   │   │
│  │  │  Public Subnet           │   │   │
│  │  │  ┌────────────────────┐  │   │   │
│  │  │  │  EC2 Instance      │  │   │   │
│  │  │  │  t3.micro          │  │   │   │
│  │  │  │  Ubuntu 22.04      │  │   │   │
│  │  │  └────────────────────┘  │   │   │
│  │  └──────────────────────────┘   │   │
│  │  ┌──────────────────────────┐   │   │
│  │  │  Private Subnet          │   │   │
│  │  │  (Reserved for future)   │   │   │
│  │  └──────────────────────────┘   │   │
│  │                                  │   │
│  │  Internet Gateway ───────────────┤───┼──► Internet
│  └──────────────────────────────────┘   │
│                                         │
│  ┌──────────────────────────────────┐   │
│  │  S3 Bucket (State Store)         │   │
│  │  - Encrypted                     │   │
│  │  - Versioned                     │   │
│  │  - File-based locking            │   │
│  └──────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

---

## 🔒 Backend Features

**File-based Locking:**
- Prevents concurrent `terraform apply` operations
- Automatic lock file: `.terraform.lock.hcl`
- No additional services needed (no DynamoDB)

**S3 Encryption:**
- State encrypted at rest using AES-256
- Secure storage in AWS managed storage

**Versioning:**
- Full history of state file versions
- Easy rollback capability
- Audit trail of changes

---

## 💰 Cost Estimation

**AWS Free Tier (12 months):**
- EC2 t3.micro: FREE (750 hours/month)
- 20GB EBS: FREE (30GB/month included)
- VPC & Security Groups: FREE
- S3 bucket: ~$0.023/GB per month (~$1/month for small state)

**Total Monthly Cost: ~$1 or FREE in free tier**

---

## ⚠️ Important Notes

### Before Running terraform apply:

1. ✅ Verify `terraform.tfvars` has correct values
2. ✅ Check S3 bucket exists and is configured
3. ✅ Ensure AWS credentials are configured
4. ✅ Review the plan output carefully

### Security Best Practices:

1. ✅ Restrict SSH access in `variables.tf`:
   ```hcl
   ssh_allowed_cidrs = ["YOUR_IP/32"]  # NOT 0.0.0.0/0
   ```

2. ✅ Use strong EC2 key pair password

3. ✅ Enable MFA on AWS console

4. ✅ Don't commit `terraform.tfvars` to git (use `.gitignore`)

---

## 🧹 Cleanup

To remove all infrastructure and avoid charges:

```bash
# Destroy all resources
terraform destroy

# Verify resources are deleted (takes 2-3 minutes)
aws ec2 describe-instances --query 'Reservations[].Instances[].State.Name'

# Optional: Delete S3 bucket (keeps state history)
aws s3 rm s3://my-terraform-state-bucket --recursive
aws s3 rb s3://my-terraform-state-bucket
```

---

## 📖 Documentation

- **README.md** - Complete documentation
- **BACKEND_GUIDE.md** - Backend configuration details

---

## ❓ Troubleshooting

### Error: "BackendInitRequired"
```bash
terraform init
```

### Error: "InvalidInstanceID.NotFound"
Wait a few seconds for instance to fully initialize, then try again.

### Error: "AccessDenied to S3 bucket"
Check AWS credentials and IAM permissions.

### Can't SSH to instance
- Verify security group allows port 22
- Check key pair permissions: `chmod 400 my-key-pair.pem`
- Wait 1-2 minutes for instance initialization

---

## 🎯 Next Steps

1. ✅ Create S3 bucket (Step 1 above)
2. ✅ Update terraform.tfvars with your values
3. ✅ Run `terraform init`
4. ✅ Run `terraform plan`
5. ✅ Run `terraform apply`
6. ✅ Test EC2 instance with SSH
7. ✅ Run `terraform destroy` when done

---

**Ready to deploy? Start with Step 1 above!**
