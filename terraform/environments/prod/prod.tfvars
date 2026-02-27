aws_region         = "us-east-1"
project_name       = "myapp"
team               = "platform"
kubernetes_version = "1.29"

vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

# Restrict kubectl access to your office/VPN CIDRs
allowed_cidr_blocks = ["0.0.0.0/0"]  # ⚠️ Tighten in production!

db_instance_class = "db.t3.medium"

github_org  = "your-github-org"   # Replace
github_repo = "three-tier-k8s"    # Replace
