// Network
resource "yandex_vpc_network" "netology-vpc" {
  name = var.network_name
}

resource "yandex_vpc_subnet" "main" {
  for_each = var.subnets_config

  name           = each.value.name
  zone           = each.value.zone
  network_id     = yandex_vpc_network.netology-vpc.id
  v4_cidr_blocks = [each.value.cidr]

  route_table_id = each.key == "private" ? yandex_vpc_route_table.private_rt.id : null
}

resource "yandex_vpc_route_table" "private_rt" {
  name       = "private-rt-${var.network_name}"
  network_id = yandex_vpc_network.netology-vpc.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = var.vm_configs["nat"].nat_ip
  }
}

// Compute Cloud
resource "yandex_compute_instance" "vm" {
  for_each = var.vm_configs

  name        = each.value.name
  platform_id = var.platform_id
  zone        = var.yc_zone

  resources {
    cores  = each.value.cores
    memory = each.value.memory
  }

  boot_disk {
    initialize_params {
      image_id = each.value.image_id
      size     = each.value.disk_size
    }
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key)}"
  }

  dynamic "network_interface" {
    for_each = [1]

    content {
      subnet_id = yandex_vpc_subnet.main[each.value.subnet_key].id
      ip_address = each.value.is_nat ? each.value.nat_ip : null

      nat = (
        each.value.is_nat || 
        (each.value.subnet_key == "public")
      ) ? true : false
    }
  }
}