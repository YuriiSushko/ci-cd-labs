variable "docker_host" {
  type = string
}

variable "port" {
  type = number
}

variable "bind_ip" {
  type = string

  validation {
    condition     = var.bind_ip == "127.0.0.1"
    error_message = "The course edge must only listen on loopback."
  }
}

variable "public_url" {
  type = string
}
