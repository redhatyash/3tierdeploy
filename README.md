# Three-Tier K8s Deployment on AWS EKS

A production-ready, GitOps-driven three-tier application deployment on AWS EKS using:
- **Terraform** — Infrastructure as Code (VPC, EKS, RDS, IAM/RBAC)
- **Helm** — Kubernetes app packaging (Frontend, Backend, Database)
- **Docker Compose** — Local development environment
- **GitHub Actions** — CI/CD with SonarQube + Trivy security scanning
- **RBAC** — K8s Role-Based Access Control
- **Network Policies** — Pod-level traffic isolation

## Architecture

```
Internet
   │
   ▼
[ALB / Ingress]
   │
   ▼
[Frontend - Nginx/React]  ──── Namespace: frontend
   │
   ▼
[Backend - Node.js API]   ──── Namespace: backend
   │
   ▼
[PostgreSQL / RDS]        ──── Namespace: database
```

## Project Structure

```
three-tier-k8s/
├── terraform/                  # IaC for AWS infra
│   ├── modules/
│   │   ├── vpc/               # VPC, subnets, IGW, NAT
│   │   ├── eks/               # EKS cluster + node groups
│   │   └── rds/               # PostgreSQL RDS
│   └── environments/
│       └── prod/              # Production tfvars + backend
├── helm/                       # Helm charts per tier
│   ├── frontend/
│   ├── backend/
│   └── database/
├── docker/                     # Docker Compose for local dev
├── k8s/                        # Raw K8s manifests
│   ├── rbac/                  # Roles, RoleBindings, ServiceAccounts
│   ├── network-policies/      # Pod traffic rules
│   └── pod-security/          # PodDisruptionBudgets, PSS labels
├── gitops/
│   └── .github/workflows/     # GitHub Actions CI/CD pipelines
└── scripts/                    # Helper scripts
```

## Quick Start

### Local Development
```bash
cd docker
docker-compose up -d
```

### Deploy Infrastructure
```bash
cd terraform/environments/prod
terraform init
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

### Deploy Application
```bash
# Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name prod-eks-cluster

# Apply RBAC
kubectl apply -f k8s/rbac/
kubectl apply -f k8s/network-policies/
kubectl apply -f k8s/pod-security/

# Deploy via Helm
helm upgrade --install frontend ./helm/frontend -n frontend --create-namespace
helm upgrade --install backend ./helm/backend -n backend --create-namespace
helm upgrade --install database ./helm/database -n database --create-namespace
```

## Security

- **Trivy** scans all Docker images before push
- **SonarQube** enforces code quality gates
- **RBAC** — least-privilege service accounts per namespace
- **Network Policies** — deny-all default, explicit allow rules
- **Pod Security Standards** — restricted profile on all namespaces
- **Secrets** managed via AWS Secrets Manager + External Secrets Operator
