output "instance_ids" {
  description = "instance name => instance ID"
  value       = module.ec2.instance_ids
}

output "private_ips" {
  description = "instance name => private IP"
  value       = module.ec2.private_ips
}
