variable "instances" {
  description = "All instances, keyed by name. One map drives every instance."
  type = map(object({
    instance_type    = string
    root_volume_type = string           # gp2, gp3, io1, io2
    root_volume_size = number           # GiB
    iops             = optional(number) # needed for io1/io2
    key_name         = string           # existing key pair
    protected        = optional(bool, false)
  }))
}

variable "environment" {
  type = string
}

variable "owner" {
  type = string
}
