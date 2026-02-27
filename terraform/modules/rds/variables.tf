variable "cluster_name"           { type = string }
variable "database_subnet_ids"    { type = list(string) }
variable "rds_sg_id"              { type = string }
variable "db_name"                { type = string; default = "appdb" }
variable "db_username"            { type = string; default = "appuser" }
variable "db_instance_class"      { type = string; default = "db.t3.medium" }
variable "db_allocated_storage"   { type = number; default = 20 }
variable "db_max_allocated_storage" { type = number; default = 100 }
variable "backup_retention_days"  { type = number; default = 7 }
variable "multi_az"               { type = bool; default = true }
variable "deletion_protection"    { type = bool; default = true }
variable "create_read_replica"    { type = bool; default = false }
variable "tags"                   { type = map(string); default = {} }
