#!/usr/bin/env bash
###############################################################################
# bootstrap.sh — First-time setup: Terraform state bucket + deploy infra
###############################################################################
set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
STATE_BUCKET="${STATE_BUCKET:-myapp-terraform-state}"
LOCK_TABLE="${LOCK_TABLE:-terraform-state-lock}"
PROJECT="${PROJECT:-myapp}"

echo "🚀 Bootstrapping Three-Tier K8s Infrastructure..."
echo "   Region:       $AWS_REGION"
echo "   State Bucket: $STATE_BUCKET"

# ── Create S3 bucket for Terraform state ─────────────────────────────────────
echo ""
echo "📦 Creating S3 state bucket..."
aws s3api create-bucket \
  --bucket "$STATE_BUCKET" \
  --region "$AWS_REGION" \
  --create-bucket-configuration LocationConstraint="$AWS_REGION" \
  2>/dev/null || echo "   Bucket already exists."

aws s3api put-bucket-versioning \
  --bucket "$STATE_BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "$STATE_BUCKET" \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

aws s3api put-public-access-block \
  --bucket "$STATE_BUCKET" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

echo "   ✅ S3 bucket configured."

# ── Create DynamoDB lock table ────────────────────────────────────────────────
echo ""
echo "🔒 Creating DynamoDB lock table..."
aws dynamodb create-table \
  --table-name "$LOCK_TABLE" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region "$AWS_REGION" \
  2>/dev/null || echo "   Table already exists."

echo "   ✅ DynamoDB lock table configured."

# ── Update Terraform backend config ──────────────────────────────────────────
echo ""
echo "📝 Updating Terraform backend config..."
sed -i "s/your-terraform-state-bucket/$STATE_BUCKET/" \
  terraform/environments/prod/main.tf

# ── Deploy Infrastructure ─────────────────────────────────────────────────────
echo ""
echo "🏗️  Initializing Terraform..."
cd terraform/environments/prod
terraform init

echo ""
echo "📋 Planning..."
terraform plan -var-file="prod.tfvars" -out=tfplan

echo ""
read -p "Apply infrastructure? (yes/no): " CONFIRM
if [[ "$CONFIRM" == "yes" ]]; then
  terraform apply tfplan
  echo ""
  echo "✅ Infrastructure deployed!"
  
  # Update kubeconfig
  CLUSTER_NAME=$(terraform output -raw cluster_name 2>/dev/null || echo "${PROJECT}-prod-eks")
  echo ""
  echo "🔧 Configuring kubectl..."
  aws eks update-kubeconfig --region "$AWS_REGION" --name "$CLUSTER_NAME"
  
  # Apply K8s manifests
  echo ""
  echo "🛡️  Applying RBAC + Network Policies..."
  cd ../../..
  kubectl apply -f k8s/rbac/
  kubectl apply -f k8s/network-policies/
  kubectl apply -f k8s/pod-security/
  echo "✅ Bootstrap complete!"
else
  echo "Aborted."
fi
