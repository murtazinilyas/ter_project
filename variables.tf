###cloud vars
variable "public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
  description = "Path to public key"
}

variable "private_key" {
  type    = string
  default = "~/.ssh/id_ed25519"
  description = "Path to private key"
}

variable "username" {
  type    = string
  default = "user"
  description = "Username"
}

variable "ingress_ports" {
  type = map(string)
  default = {
    "SSH access"   = "22",
    "App access"   = "8090"
  }
  description = "Ingress ports. Port 8090 added for app availability"
}

variable "db_version" {
  type        = string
  default     = "8.0"
  description = "Database version"
}

variable "db_disk_size" {
  type        = number
  default     = 10
  description = "Database disk size in GB"
}

variable "db_disk_type" {
  type        = string
  default     = "network-ssd"
  description = "Database disk type"
}

variable "db_preset_id" {
  type        = string
  default     ="s4a-c2-m8"
  description = "Database preset id"
}

variable "path_to_app" {
  type        = string
  default     = "/home/van/ter-homeworks/ter_project/app"
  description = "Path to app directory"
}

variable "env_name" {
  type        = string
  default     = "mia-project"
  description = "Environment name"
}

variable "db_name" {
  type        = string
  default     = "mia_project_db"
  description = "Database name. If we use var.env_name, database won't create, just crash"
}