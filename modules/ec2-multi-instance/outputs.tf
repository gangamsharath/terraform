locals {
  all = merge(aws_instance.normal, aws_instance.protected)
}

output "instance_ids" {
  value = { for name, i in local.all : name => i.id }
}

output "private_ips" {
  value = { for name, i in local.all : name => i.private_ip }
}
