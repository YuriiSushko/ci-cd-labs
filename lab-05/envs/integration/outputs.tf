output "url" {
  value = "${trimsuffix(var.public_url, "/")}/integration"
}
