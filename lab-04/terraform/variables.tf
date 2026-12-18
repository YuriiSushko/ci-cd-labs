variable "docker_host" {
  type = string
}

variable "bind_ip" {
  type = string
}

variable "port" {
  type = number
}

variable "replicas" {
  type    = number
  default = 2
}

variable "public_url" {
  type = string
}
