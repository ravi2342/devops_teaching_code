# 🚀 DevOps Teaching Repository

Comprehensive learning materials for DevOps practices, tools, and technologies. This repository includes practical scripts, infrastructure-as-code examples, and Kubernetes demonstrations designed for teaching and interview preparation.

---

## 📁 Repository Structure

### 1️⃣ **shell_scripting_practice/** - Bash DevOps Scripts
Practical shell scripts for common DevOps tasks. Ideal for learning command-line automation.

**Contents:** 9 essential scripts
- `1_server_health.sh` - Monitor CPU, memory, disk, load average
- `2_backup.sh` - Create compressed backups with retention policy
- `3_cleanup_logs.sh` - Remove old logs, compress recent ones
- `4_docker_cleanup.sh` - Clean up stopped containers and dangling images
- `5_manage_nginx.sh` - Control web server (start/stop/restart/reload/status)
- `6_monitor_system.sh` - Display system metrics and top processes
- `7_deploy_app.sh` - Deploy/update applications from Git
- `8_check_ssl.sh` - Verify SSL certificate expiration dates
- `9_monitor_process.sh` - Check process status and resource usage

**Use Cases:**
- Automation scripts for system administration
- Interview preparation (common DevOps questions)
- Learning shell scripting fundamentals
- Server maintenance tasks

**Get Started:**
```bash
cd shell_scripting_practice
./1_server_health.sh
```

---

### 2️⃣ **python_practice/** - Python DevOps Scripts
Same functionality as shell scripts but written in Python. Perfect for learning Python automation and comparing shell vs Python approaches.

**Contents:** 9 equivalent Python scripts
- `1_server_health.py` - System health monitoring
- `2_backup.py` - Backup creation and compression
- `3_monitor_process.py` - Process monitoring
- `4_log_analyzer.py` - Log file analysis and statistics
- `5_docker_cleanup.py` - Docker resource cleanup
- `6_cleanup_logs.py` - Log rotation and compression
- `7_git_deployment.py` - Git-based application deployment
- `8_service_management.py` - Systemd service control
- `9_ssl_check.py` - SSL certificate validation

**Use Cases:**
- Learning Python for DevOps automation
- Comparing shell scripting vs Python approaches
- Building complex automation tools
- Cross-platform DevOps scripts

**Get Started:**
```bash
cd python_practice
python3 1_server_health.py
python3 3_monitor_process.py nginx
```

---

### 3️⃣ **terraform_practice/** - Infrastructure as Code
Complete Terraform examples for AWS EC2 deployment, demonstrating different architectural approaches.

**Sub-folders:**
- **without_module/** - Flat structure (learning approach)
  - 10 files in single directory
  - Best for understanding Terraform basics
  - Quick prototypes and demos
  
- **with_module/** - Modular structure (production approach)
  - 20 files organized by function
  - Reusable modules for VPC, IAM, security groups, EC2
  - Best practices and scalability
  
- **jyothi-practice/** - Additional practice materials

**Key Files:**
- `providers.tf` - AWS provider configuration
- `main.tf` - Resource definitions
- `variables.tf` - Input variables
- `outputs.tf` - Infrastructure outputs
- `terraform.tfvars` - Configuration values
- `QUICKSTART.md` - Deployment guide

**Use Cases:**
- Learning Terraform fundamentals
- AWS infrastructure deployment
- Understanding IaC best practices
- Comparing flat vs modular approaches

**Get Started:**
```bash
cd terraform_practice/without_module
# OR
cd terraform_practice/with_module
cat QUICKSTART.md
```

**Cost Info:** All resources within AWS free tier (~$0/month)

---

### 4️⃣ **k8s-practice/** - Kubernetes Manifests
Extensive collection of Kubernetes YAML examples covering all major Kubernetes concepts and objects.

**Topics Covered:**
- **Core Concepts** - Pods, ReplicaSets, Deployments, StatefulSets
- **Services** - ClusterIP, NodePort, LoadBalancer, Ingress
- **Storage** - Volumes (EmptyDir, HostPath), PersistentVolumes, PersistentVolumeClaims
- **Configuration** - ConfigMaps, Secrets, Init Containers
- **Networking** - NetworkPolicies, Ingress rules, Affinity policies
- **Advanced** - Jobs, CronJobs, DaemonSets, HPA (Horizontal Pod Autoscaler)
- **Security** - RBAC (Role-Based Access Control), Pod Security, Resource Quotas
- **High Availability** - Pod Disruption Budgets, Taints & Tolerations

**File Organization:**
- `README.md` - Overview and quick start
- `CLUSTERIP_README.md` - Internal service testing guide
- `NODEPORT_README.md` - External service testing guide
- `COMPLETE_GUIDE.md` - Full Kubernetes concepts guide
- `*-demo.yaml` - Working examples for each concept

**Use Cases:**
- Learning Kubernetes objects and concepts
- Understanding service networking
- Testing deployments and scaling
- Interview preparation for K8s roles

**Get Started:**
```bash
cd k8s-practice
# Read main guide
cat README.md
# Apply example deployment
kubectl apply -f deployment-demo.yaml
```

---

### 5️⃣ **java_practice/** - Java Application with Docker
Complete Java/Maven application with Docker containerization examples.

**Contents:**
- `pom.xml` - Maven project configuration
- `src/` - Java application source code
- `Dockerfile` - Single-stage Docker image
- `Dockerfile.multistage` - Multi-stage Docker image (optimized)
- `docker-compose.yml` - Docker Compose orchestration
- `Jenkinsfile` - CI/CD pipeline definition
- `DOCKER.md` - Detailed Docker guide

**Use Cases:**
- Learning Java application containerization
- Understanding Docker best practices
- Building multi-stage Docker images
- Introduction to CI/CD pipelines
- Docker Compose for local development

**Get Started:**
```bash
cd java_practice
docker build -t java-app .
docker run java-app
# OR
docker-compose up
```

---

## 🎯 Learning Paths

### Path 1: Shell Scripting Fundamentals
```
shell_scripting_practice/ 
  ↓
Review each script (1-9) with detailed comments
  ↓
Run scripts on local machine or VM
  ↓
Understand command-line tools (top, free, docker, git, openssl)
```

### Path 2: Python for DevOps
```
python_practice/
  ↓
Compare Python scripts with shell equivalents
  ↓
Understand os.popen() and subprocess modules
  ↓
Extend scripts with error handling and logging
```

### Path 3: Infrastructure as Code (Terraform)
```
terraform_practice/without_module/  (Start here)
  ↓
Understand basic HCL syntax
  ↓
Deploy to AWS free tier
  ↓
terraform_practice/with_module/  (Advanced)
  ↓
Learn modular architecture
  ↓
Reuse and extend modules
```

### Path 4: Container & Orchestration
```
java_practice/
  ↓
Learn Docker concepts and multi-stage builds
  ↓
k8s-practice/
  ↓
Understand Kubernetes objects
  ↓
Deploy and test services
```

---

## 🚀 Quick Start by Role

### 👨‍💻 Beginner DevOps Engineer
1. Start with `shell_scripting_practice/` - Learn automation basics
2. Move to `python_practice/` - Expand to Python automation
3. Try `terraform_practice/without_module/` - Intro to IaC

### 🏢 Intermediate DevOps Engineer
1. Review `terraform_practice/with_module/` - Learn best practices
2. Explore `k8s-practice/` - Kubernetes fundamentals
3. Build on `java_practice/` - Containerization and CI/CD

### 🏗️ Advanced/SRE
1. Master `terraform_practice/with_module/` - Production patterns
2. Deep dive into `k8s-practice/` - All advanced topics
3. Implement in `java_practice/` - Full stack automation

### 🎓 Interview Preparation
- **Linux Admin Questions** → `shell_scripting_practice/`
- **Python Automation** → `python_practice/`
- **Infrastructure** → `terraform_practice/`
- **Kubernetes** → `k8s-practice/`
- **Docker/CI-CD** → `java_practice/`

---

## 📊 Skills Covered

| Skill | Folder | Level |
|-------|--------|-------|
| Shell Scripting | `shell_scripting_practice/` | Beginner |
| Python Automation | `python_practice/` | Beginner |
| Terraform/IaC | `terraform_practice/` | Intermediate |
| Kubernetes | `k8s-practice/` | Intermediate |
| Docker | `java_practice/` | Beginner |
| CI/CD Pipelines | `java_practice/` | Intermediate |
| AWS | `terraform_practice/` | Intermediate |

---

## 🔧 Requirements

- **Shell Scripts**: Linux/macOS with bash, Docker, git, openssl
- **Python Scripts**: Python 3.6+
- **Terraform**: Terraform 1.0+, AWS CLI, AWS Account (free tier)
- **Kubernetes**: kubectl, Kind/Minikube, Docker
- **Java**: Java 11+, Maven, Docker

---

## 📝 Notes

- All scripts include detailed comments for educational purposes
- Code is intentionally simple and readable, not production-optimized
- Each folder contains its own README.md with detailed instructions
- Free tier compatible where applicable
- Scripts are cross-platform compatible (Linux/macOS)

---

## 🤝 Contributing

This repository is designed for teaching and learning. Feel free to:
- Modify scripts for your use cases
- Add more examples and explanations
- Create variations and experiments
- Share improvements

---

## 📚 Additional Resources

Refer to individual folder README.md files for:
- Detailed setup instructions
- Code walkthroughs and explanations
- Real-world use cases
- Troubleshooting guides
- Advanced configurations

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
