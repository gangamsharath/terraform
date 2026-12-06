module "ec2" {
  source = "../modules/ec2-multi-instance"

  instances   = var.instances
  environment = var.environment
  owner       = var.owner
}
