# 🚀 Cloud-Native TaskApp Deployment

A production-grade, highly available TaskApp deployed on AWS using Kubernetes (Kops), Terraform, and Docker.

## 📋 Project Overview

TaskApp is a full-stack task management application consisting of:
- **Frontend**: React + TypeScript + Vite
- **Backend**: Flask (Python) REST API
- **Database**: PostgreSQL
- **Infrastructure**: AWS with multi-AZ high availability

## 🏗 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     AWS Cloud                                │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                 Route53 (DNS)                        │    │
│  │  taskapp.tife.name.ng → Frontend                    │    │
│  │  api.tife.name.ng → Backend API                     │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              Application Load Balancer               │    │
│  │         SSL Termination (cert-manager/ACM)           │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              Kubernetes Cluster (Kops)               │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐          │    │
│  │  │ Master 1 │  │ Master 2 │  │ Master 3 │          │    │
│  │  │ (AZ-a)   │  │ (AZ-b)   │  │ (AZ-c)   │          │    │
│  │  └──────────┘  └──────────┘  └──────────┘          │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐          │    │
│  │  │ Worker 1 │  │ Worker 2 │  │ Worker 3 │          │    │
│  │  │ (AZ-a)   │  │ (AZ-b)   │  │ (AZ-c)   │          │    │
│  │  └──────────┘  └──────────┘  └──────────┘          │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │               AWS Resources (Terraform)              │    │
│  │  • VPC with 6 subnets (3 public, 3 private)          │    │
│  │  • NAT Gateways (redundant)                          │    │
│  │  • S3 Buckets (Terraform state, Kops state, etcd)    │    │
│  │  • DynamoDB (state locking)                          │    │
│  │  • IAM Roles (least privilege)                       │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## 🌐 Live Endpoints

| Service | URL |
|---------|-----|
| **Frontend** | https://taskapp.tife.name.ng |
| **Backend API** | https://api.tife.name.ng |
| **Health Check** | https://api.tife.name.ng/api/health |

## 🛠 Tech Stack

### Infrastructure
- **Cloud Provider**: AWS
- **Container Orchestration**: Kubernetes (Kops v1.28+)
- **Infrastructure as Code**: Terraform
- **DNS**: Route53 with delegated NS records

### Application
- **Frontend**: React 18, TypeScript, Vite, TailwindCSS
- **Backend**: Flask (Python), SQLAlchemy
- **Database**: PostgreSQL 15
- **Web Server**: Nginx (frontend), Gunicorn (backend)

### DevOps & Security
- **CI/CD**: Docker Hub + kubectl
- **SSL/TLS**: Let's Encrypt via cert-manager
- **Secrets**: Sealed Secrets / Kubernetes Secrets
- **Storage**: AWS EBS (gp3) with CSI driver

## 📁 Repository Structure

```
taskapp/
├── taskapp_frontend/          # React + TypeScript + Vite
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── src/
│   └── .env.production
├── taskapp_backend/           # Flask API
│   ├── Dockerfile
│   ├── app/
│   │   ├── routes.py
│   │   ├── models.py
│   │   └── auth.py
│   └── requirements.txt
├── terraform/                 # AWS Infrastructure
│   ├── modules/
│   │   ├── vpc/
│   │   ├── iam/
│   │   └── dns/
│   ├── main.tf
│   └── variables.tf
├── k8s/                       # Kubernetes Manifests
│   ├── base/
│   │   ├── frontend-deployment.yaml
│   │   ├── backend-deployment.yaml
│   │   ├── postgres-statefulset.yaml
│   │   └── ingress.yaml
│   └── production/
│       └── kustomization.yaml
├── docs/
│   ├── architecture.md
│   ├── runbook.md
│   └── cost-analysis.md
└── README.md
```

## 🚀 Quick Start

### Prerequisites
- AWS CLI configured with appropriate credentials
- kubectl, kops, terraform installed
- Docker installed
- Registered domain with NS delegation to Route53

### 1. Clone the Repository
```bash
git clone <your-repo-url>
cd taskapp
```

### 2. Deploy Infrastructure with Terraform
```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. Create Kubernetes Cluster with Kops
```bash
cd ../kops
kops create cluster \
  --cloud=aws \
  --zones=us-east-1a,us-east-1b,us-east-1c \
  --master-count=3 \
  --node-count=3 \
  --node-size=t3.medium \
  --master-size=t3.medium \
  --networking=calico \
  --topology=private \
  --api-loadbalancer-type=public \
  --state=s3://your-kops-state-bucket \
  taskapp.yourdomain.com

kops update cluster --yes
kops validate cluster --wait 10m
```

### 4. Deploy the Application
```bash
cd ../k8s
kubectl apply -k base/
kubectl apply -k production/
```

### 5. Configure SSL/TLS
```bash
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.14.0/cert-manager.yaml
kubectl apply -f issuer.yaml
kubectl apply -f certificate.yaml
```

## 🔒 Security Features

- **Private Subnet Topology**: All nodes in private subnets without public IPs
- **NAT Gateways**: Redundant NAT Gateways for outbound internet access
- **IAM Least Privilege**: Separate roles for cluster creation vs operations
- **Secrets Management**: No plaintext secrets in Git (Sealed Secrets)
- **Encrypted Storage**: EBS volumes encrypted at rest
- **Network Policies**: Calico CNI with NetworkPolicy enforcement
- **Non-Root Containers**: Pods run as non-root users

## 📊 High Availability

- **3 Masters**: Distributed across 3 Availability Zones
- **3 Workers**: Distributed across 3 AZs with auto-scaling
- **Redundant NAT Gateways**: No single point of failure for outbound traffic
- **etcd Backups**: Automated daily snapshots to S3
- **Persistent Storage**: EBS-backed PostgreSQL with retain policy
- **Zero-Downtime Deployments**: Rolling update strategy

## 🔄 Deployment Workflow

### Building and Pushing Images
```bash
# Frontend
cd taskapp_frontend
docker build --build-arg VITE_API_URL=https://api.tife.name.ng/api -t obpeter/taskapp-frontend:1.0.x .
docker push obpeter/taskapp-frontend:1.0.x

# Backend
cd ../taskapp_backend
docker build -t obpeter/taskapp-backend:1.0.x .
docker push obpeter/taskapp-backend:1.0.x
```

### Updating Kubernetes
```bash
kubectl set image deployment/frontend frontend=obpeter/taskapp-frontend:1.0.x -n taskapp
kubectl set image deployment/backend backend=obpeter/taskapp-backend:1.0.x -n taskapp
kubectl rollout status deployment/frontend -n taskapp
```

## 🧪 Validation

### Health Checks
```bash
# API Health
curl https://api.tife.name.ng/api/health

# Cluster Status
kops validate cluster
kubectl get nodes
kubectl get pods -n taskapp -o wide
```

### SSL Verification
```bash
curl -I https://taskapp.tife.name.ng
openssl s_client -connect taskapp.tife.name.ng:443 -servername taskapp.tife.name.ng
```

## 📈 Cost Estimation (Monthly)

| Service | Estimated Cost |
|---------|---------------|
| EC2 (3 masters + 3 workers) | ~$150-200 |
| EBS Volumes | ~$30-50 |
| NAT Gateways (2) | ~$64 |
| Load Balancer | ~$20 |
| Route53 | ~$0.50 |
| S3 | ~$5 |
| **Total** | **~$270-340** |

*See docs/cost-analysis.md for detailed breakdown*

## 🗑 Cleanup

```bash
# Destroy Kubernetes cluster
kops delete cluster --yes

# Destroy AWS infrastructure
cd terraform
terraform destroy
```

## 📚 Documentation

- [Architecture & Design Decisions](docs/architecture.md)
- [Operational Runbook](docs/runbook.md)
- [Cost Analysis](docs/cost-analysis.md)

## 👨‍💻 Author

**Bopes** - [GitHub Profile](https://github.com/yourusername)

## 📄 License

This project is part of a capstone project for educational purposes.

## 🏆 Achievements

- ✅ Multi-master Kubernetes cluster across 3 AZs
- ✅ Private subnet topology (no public node IPs)
- ✅ HTTPS with auto-renewing SSL certificates
- ✅ Infrastructure as Code (Terraform + Kops)
- ✅ Zero-downtime rolling updates
- ✅ Persistent storage with EBS
- ✅ Secrets management (no plaintext in Git)
- ✅ etcd backups to S3
- ✅ Health checks and resource limits configured
EOF
```

This creates a comprehensive README that covers all the requirements from your challenge. It documents:
- Architecture diagram
- Live endpoints
- Tech stack
- Repository structure
- Quick start guide
- Security features
- HA design
- Deployment workflow
- Validation commands
- Cost estimation
- Cleanup instructions