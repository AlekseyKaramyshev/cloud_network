# Global Settings
variable "cloud_id" {
  type        = string
  default     = "XXXXXXX"
}

variable "folder_id" {
  type        = string
  default     = "XXXXXXX"
}

variable "yc_zone" {
  description = "Availability Zones"
  type        = string
  default     = "ru-central1-a"
}

// Network Setup
variable "network_name" {
  type    = string
  default = "netology-vpc"
}

variable "subnets_config" {
  description = "Network Setup: name, zone, CIDR"
  type = map(object({
    name = string
    cidr = string
    zone = string
  }))
  default = {
    public  = { name = "public",  cidr = "192.168.10.0/24", zone = "ru-central1-a" }
    private = { name = "private", cidr = "192.168.20.0/24", zone = "ru-central1-a" }
  }
}

// Compute Instances
variable "vm_configs" {
  description = "Map for unified instances configuration"
  type = map(object({
    name          = string
    subnet_key    = string
    is_nat        = bool
    nat_ip        = string
    cores         = number
    memory        = number
    disk_size     = number
    image_id      = string
  }))
  default = {
    nat = {
      name       = "nat-gateway",
      subnet_key = "public",
      is_nat     = true,
      nat_ip     = "192.168.10.254"
      cores      = 2,
      memory     = 2,
      disk_size  = 15,
      image_id   = "fd80mrhj8fl2oe87o4e1"
    },
    vm_public = {
      name       = "vm-public",
      subnet_key = "public",
      is_nat     = false,
      nat_ip     = "",
      cores      = 2,
      memory     = 2,
      disk_size  = 15,
      image_id   = "fd80mrhj8fl2oe87o4e1"
    },
    vm_private = {
      name       = "vm-private",
      subnet_key = "private",
      is_nat     = false,
      nat_ip     = "",
      cores      = 2,
      memory     = 2,
      disk_size  = 15,
      image_id   = "fd80mrhj8fl2oe87o4e1"
    }
  }
}

# Meta Variables
variable "ssh_public_key" {
  description = "Public key"
  type    = string
  default = ".ssh/supernonsecretpublickey"
}

variable "platform_id" {
  description = "Platform"
  type        = string
  default     = "standard-v1"
}