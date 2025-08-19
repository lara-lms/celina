variable "app_name" {
  type = string
  default = "celina-frontend"
}

variable "app_container_port" {
  type = number
  default = 5173
}

variable "total_replicas" {
  type = number
  default = 1
}

variable "docker_repository_name" {
  type = string
  default = "alaninformatica"
}

variable "celina_backend_api_url" {
  type = string
  default = "http://celina-backend.lara.local"
}

variable "domain_name" {
  type = string
  default = "celina.lara.local"
}