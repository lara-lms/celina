variable "app_name" {
  type = string
  default = "celina-backend"
}

variable "app_container_port" {
  type = number
  default = 4000
}

variable "total_replicas" {
  type = number
  default = 1
}

variable "docker_repository_name" {
  type = string
  default = "alaninformatica"
}

variable "db_password" {
  type = string
  sensitive = true
  description = "Celina Backend Database Password used for database deployment"
}

variable "db_url" {
  type = string
  sensitive = true
  description = "Celina Backend Database URL used for backend deployment"
}

variable "domain_name" {
  type = string
  default = "celina-backend.lara.local"
}