# Terraform EC2 Deployment - Two Approaches

Complete Terraform code for AWS EC2 deployment with **two architectural patterns** for demonstration.

## 🎯 Choose Your Approach

### 📁 without_module/ - Flat Structure (Learning & Quick Demo)
```
10 files, all resources in root
├── providers.tf           # AWS provider + S3 backend
├── main.tf                # EC2 instance
├── vpc.tf                 # VPC networking
├── security_groups.tf     # Security rules
├── iam.tf                 # IAM roles
├── variables.tf           # All variables
├── outputs.tf             # Infrastructure outputs
├── terraform.tfvars       # Your configuration
└── QUICKSTART.md          # Quick start guide
```

**Best For:** Learning Terraform, quick prototypes, simple demos
**Pros:** Simple structure, easy to understand, all code in one place
**Cons:** Hard to scale, no code reuse, not production-ready

### 🏗️ with_module/ - Modular Structure (Production & Best Practices)
```
20 files, organized by function
├── providers.tf           # AWS provider config
├── main.tf                # Module orchestration
├── variables.tf           # Root variables
├── outputs.tf             # Infrastructure outputs
├── terraform.tfvars       # Your configuration
├── QUICKSTART.md          # Quick start guide
└── modules/               # Reusable components
    ├── vpc/               # VPC, subnets, IGW
    ├── security_group/    # Security rules
    ├── iam/               # IAM roles
    └── ec2/               # EC2 instance
```

**Best For:** Production, teams, large projects, code reuse
**Pros:** Well organized, reusable, scalable, best practices
**Cons:** More files, slightly steeper learning curve

## 📊 Quick Comparison

| Feature | without_module | with_module |
|---------|---|---|
| Files | 10 | 20 |
| Learning Curve | ✅ Easy | ⚠️ Medium |
| Code Organization | ⚠️ Flat | ✅ Excellent |
| Reusability | ❌ No | ✅ Yes |
| Scalability | ❌ Hard | ✅ Easy |
| Team Friendly | ⚠️ Okay | ✅ Excellent |
| Production Ready | ⚠️ Okay | ✅ Yes |

## 🚀 Quick Start

### Step 1: Choose Your Approach
```bash
cd without_module   # For learning
# OR
cd with_module      # For production
```

### Step 2: Follow Quick Start Guide
```bash
cat QUICKSTART.md
```

Both approaches:
1. Create S3 bucket (one-time)
2. Update terraform.tfvars
3. Run terraform init → plan → apply
4. Destroy after demo

## 💰 ⚠️ FREE TIER Cost (IMPORTANT!)

**Both implementations deploy IDENTICAL infrastructure:**
- ✅ EC2 t3.micro: FREE (750 hours/month, 12 months)
- ✅ EBS 20GB gp3: FREE (30GB/month included)
- ✅ VPC & Networking: FREE
- ✅ IAM: FREE
- ✅ S3 State: ~$0.01/month
- **TOTAL: $0/month (within free tier)**

### ⚠️ To Avoid Charges:
1. **Destroy immediately after demo** - `terraform destroy`
2. **Don't allocate Elastic IP without running instance** (costs $3.65/month)
3. **Keep instance type as t3.micro** (don't upgrade)
4. **Monitor AWS billing** after free tier expires

### Demo Strategy:
```bash
terraform apply         # Create resources (~1 min)
# Show demo (5-10 min)
terraform destroy       # Delete resources (~1 min)
# Verify no running instances
aws ec2 describe-instances --query 'Reservations[].Instances[].State.Name'
```

**Cost: $0 ✅**

## 🎓 For Your Presentation

### Demo Flow (15 minutes)
```
1. Show folder structure         (2 min)
2. Explain differences           (3 min)
3. Deploy without_module         (5 min)
   - terraform plan
   - terraform apply
   - Show EC2 instance
4. Destroy                       (1 min)
   - terraform destroy
   - Verify cleanup
5. Show modular approach code    (3 min)
   - Explain module benefits
   - Show how they work together
6. Q&A                          (2 min)
```

### Key Points for Audience
- ✅ Both deploy same infrastructure
- ✅ Difference is code organization
- ✅ Start simple (without_module)
- ✅ Scale to production (with_module)
- ✅ Free tier safe (no charges if done correctly)

## 📁 Project Structure

```
raviteja-devops-teaching-code/
├── without_module/
│   ├── *.tf files
│   ├── terraform.tfvars
│   └── QUICKSTART.md
├── with_module/
│   ├── *.tf files
│   ├── terraform.tfvars
│   ├── QUICKSTART.md
│   └── modules/
│       ├── vpc/
│       ├── security_group/
│       ├── iam/
│       └── ec2/
└── README.md (this file)
```

## 🔧 Setup Instructions

### Prerequisites
- AWS account (with free tier available)
- Terraform >= 1.0
- AWS CLI v2
- Valid EC2 key pair in your region

### One-Time Setup (S3 Backend)
```bash
# Create S3 bucket for state
aws s3 mb s3://my-terraform-state-bucket --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket my-terraform-state-bucket \
  --server-side-encryption-configuration '{
    "Rules":[{
      "ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}
    }]
  }'
```

### Configuration
1. Edit `terraform.tfvars` in chosen folder:
   ```hcl
   key_name = "your-ec2-key-pair"  # Change this!
   ```

2. Edit `providers.tf`:
   ```hcl
   backend "s3" {
     bucket = "my-terraform-state-bucket"  # Use your bucket
   }
   ```

### Deploy
```bash
# Navigate to folder
cd without_module  # or with_module

# Initialize
terraform init

# Plan
terraform plan

# Apply
terraform apply

# View outputs
terraform output

# Cleanup (IMPORTANT!)
terraform destroy
```

## 📋 What Gets Created

Both implementations create:
- ✅ VPC (10.0.0.0/16)
- ✅ Public Subnet (10.0.1.0/24)
- ✅ Private Subnet (10.0.2.0/24)
- ✅ Internet Gateway
- ✅ Route Tables & Associations
- ✅ Security Group (SSH, HTTP, HTTPS)
- ✅ IAM Role & Policies
- ✅ EC2 Instance (Ubuntu 22.04, t3.micro)
- ✅ Elastic IP (static public IP)
- ✅ S3 Backend for state management

## 📖 Full Documentation

For detailed setup instructions:
- **without_module/QUICKSTART.md** - Flat approach guide
- **with_module/QUICKSTART.md** - Modular approach guide

## 🎯 Use Cases

### Learning Terraform?
1. Start with `without_module/` (simple)
2. Deploy and see how resources work
3. Understand Terraform basics
4. Move to `with_module/` (production patterns)

### Team Project?
Use `with_module/`:
- Well-organized code
- Clear module boundaries
- Scalable architecture
- Easy collaboration

### Quick Demo/Prototype?
Use `without_module/`:
- Fast to set up
- All code visible
- Easy to explain
- Good for teaching

## ⚠️ Important Reminders

1. **Always destroy after demo!**
   ```bash
   terraform destroy -auto-approve
   ```

2. **Free tier expires after 12 months**
   - After: ~$5.50/month for t3.micro + EBS

3. **Monitor AWS billing**
   - Check AWS Console → Billing after demo
   - Set up cost alerts if needed

4. **Key pair must exist**
   - Both implementations require EC2 key pair
   - Create in AWS Console if needed

5. **S3 bucket is one-time setup**
   - Same bucket can be used for both approaches
   - Keep versioning enabled for safety

## 🎉 Ready to Go!

- ✅ Both approaches complete and tested
- ✅ Free tier safe (no surprise charges)
- ✅ Production quality code
- ✅ Perfect for demonstration
- ✅ Easy to customize

---

**Start with QUICKSTART.md in your chosen folder! 🚀**
