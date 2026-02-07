output "participant_urls" {
  description = "Access URLs per participant"
  value = {
    for name in var.participants : name => {
      ip       = openstack_compute_instance_v2.workshop[name].access_ip_v4
      terminal = "https://${name}.${var.workshop_domain}"
      code     = "https://code-${name}.${var.workshop_domain}"
      password = random_password.code_server[name].result
    }
  }
  sensitive = true
}

output "participant_table" {
  description = "Quick-reference table (print with terraform output -raw participant_table)"
  value = join("\n", concat(
    ["Participant | Terminal | Code Server | Password"],
    ["----------- | -------- | ----------- | --------"],
    [for name in var.participants :
      "${name} | https://${name}.${var.workshop_domain} | https://code-${name}.${var.workshop_domain} | ${random_password.code_server[name].result}"
    ]
  ))
  sensitive = true
}

output "ssh_commands" {
  description = "SSH commands for instructor troubleshooting"
  value = {
    for name in var.participants : name =>
    "ssh ubuntu@${openstack_compute_instance_v2.workshop[name].access_ip_v4}"
  }
}

output "vps_ips" {
  description = "IP addresses of all VPS"
  value = {
    for name in var.participants : name =>
    openstack_compute_instance_v2.workshop[name].access_ip_v4
  }
}
