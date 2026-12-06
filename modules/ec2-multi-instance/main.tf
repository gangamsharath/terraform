terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
}

# Latest Amazon Linux 2023 AMI

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

# Split the one input map into normal and protected instances.
# Reason: prevent_destroy cannot come from a variable, so the protected
# instance needs its own resource block with prevent_destroy = true.
locals {
  normal    = { for name, cfg in var.instances : name => cfg if !cfg.protected }
  protected = { for name, cfg in var.instances : name => cfg if cfg.protected }
}

resource "aws_instance" "normal" {
  for_each = local.normal

  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = each.value.instance_type
  key_name      = each.value.key_name

  metadata_options {
    http_tokens = "required" # IMDSv2 only (blocks SSRF credential theft)
  }

  root_block_device {
    volume_type = each.value.root_volume_type
    volume_size = each.value.root_volume_size
    iops        = each.value.iops
    encrypted   = true
  }

  tags = {
    Name        = each.key
    Environment = var.environment
    Owner       = var.owner
  }
}

resource "aws_instance" "protected" {
  for_each = local.protected

  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = each.value.instance_type
  key_name      = each.value.key_name

  metadata_options {
    http_tokens = "required" # IMDSv2 only (blocks SSRF credential theft)
  }

  root_block_device {
    volume_type = each.value.root_volume_type
    volume_size = each.value.root_volume_size
    iops        = each.value.iops
    encrypted   = true
  }

  tags = {
    Name        = each.key
    Environment = var.environment
    Owner       = var.owner
  }

  lifecycle {
    prevent_destroy = true # terraform destroy / replace will fail for this instance
  }
}
