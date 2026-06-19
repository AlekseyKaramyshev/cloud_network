output "summary" {
  value = <<EOT
=== YANDEX CLOUD INFRA ===

VPC: ${yandex_vpc_network.netology-vpc.name} (ID: ${yandex_vpc_network.netology-vpc.id})

Network:
${join("\n", [
  for key, subnet in yandex_vpc_subnet.main : 
  "  - ${subnet.name}: ${subnet.v4_cidr_blocks[0]} (ID: ${subnet.id})"
])}

Compute Cloud:
${join("\n", [
  for key, vm in yandex_compute_instance.vm : 
  <<MSG
  - ${vm.name} (${key}):
      * Status: ${vm.status}
      * Internal IPv4: ${vm.network_interface.0.ip_address}
      ${vm.network_interface.0.nat_ip_address != "" ? "      * Public IPv4: ${vm.network_interface.0.nat_ip_address}" : ""}
      * Subnet ID: ${vm.network_interface.0.subnet_id}
MSG
])}

Routing Table (Private):
  - ID: ${yandex_vpc_route_table.private_rt.id}
  - Route: 0.0.0.0/0 -> ${var.vm_configs["nat"].nat_ip}

=== Summary ===
1. SSH to vm-public (via pulbic IPv4 from above).
2. Ping 8.8.8.8 from vm-public.
3. SSH from vm-public to vm-private (via internal IPv4).
4. Ping 8.8.8.8 from vm-private.

EOT
  description = "Instrastructure Summary"
}
