variable "region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "owner" {
  type    = string
  default = "sharath"
}

# The single variable that drives all 5 instances.
variable "instances" {
  type = map(object({
    instance_type    = string
    root_volume_type = string
    root_volume_size = number
    iops             = optional(number)
    key_name         = string
    protected        = optional(bool, false)
  }))

  default = {
    web-01   = { instance_type = "t3.micro", root_volume_type = "gp3", root_volume_size = 10, key_name = "key-web-01" }
    web-02   = { instance_type = "t3.small", root_volume_type = "gp2", root_volume_size = 15, key_name = "key-web-02" }
    app-01   = { instance_type = "t3.medium", root_volume_type = "gp3", root_volume_size = 20, key_name = "key-app-01" }
    batch-01 = { instance_type = "c5.large", root_volume_type = "io1", root_volume_size = 25, iops = 1000, key_name = "key-batch-01" }
    db-01    = { instance_type = "m5.large", root_volume_type = "io2", root_volume_size = 50, iops = 3000, key_name = "key-db-01", protected = true }
  }
}
