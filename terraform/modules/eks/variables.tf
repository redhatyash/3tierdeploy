variable "cluster_name"        { type = string }
variable "kubernetes_version"  { type = string; default = "1.29" }
variable "public_subnet_ids"   { type = list(string) }
variable "private_subnet_ids"  { type = list(string) }
variable "eks_nodes_sg_id"     { type = string }
variable "tags"                { type = map(string); default = {} }

variable "cluster_endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
  description = "Restrict kubectl access to specific CIDRs in production"
}

variable "node_groups" {
  description = "Map of node group configurations"
  type = map(object({
    instance_types  = list(string)
    capacity_type   = string
    desired_size    = number
    min_size        = number
    max_size        = number
    disk_size_gb    = number
    labels          = map(string)
    taints          = list(object({ key = string; value = string; effect = string }))
  }))
  default = {
    general = {
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
      desired_size   = 2
      min_size       = 1
      max_size       = 5
      disk_size_gb   = 50
      labels         = {}
      taints         = []
    }
  }
}

variable "additional_iam_roles" {
  description = "Additional IAM roles to map in aws-auth (e.g. CI/CD role)"
  type = list(object({
    rolearn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}
