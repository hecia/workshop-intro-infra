locals {
  participants = toset(var.participants)

  service_dns_records = {
    for pair in setproduct(var.participants, var.workshop_services) :
    "${pair[1]}-${pair[0]}" => {
      participant = pair[0]
      service     = pair[1]
    }
  }
}


resource "openstack_compute_keypair_v2" "workshop" {
  name       = "workshop-instructor"
  public_key = var.ssh_public_key
  region     = "GRA9"
}





resource "random_password" "code_server" {
  for_each = local.participants
  length   = 12
  special  = false
}

resource "openstack_compute_instance_v2" "workshop" {
  for_each    = local.participants
  region      = "GRA9"
  name        = "workshop-${each.key}"
  image_name  = "Ubuntu 24.04"
  flavor_name = var.flavor_name
  key_pair    = openstack_compute_keypair_v2.workshop.name


  network {
    name = "Ext-Net"
  }

  user_data = templatefile("${path.module}/../cloud-init/config.yaml.tpl", {
    participant_name     = each.key
    workshop_domain      = var.workshop_domain
    code_server_password = random_password.code_server[each.key].result
  })

  lifecycle {
    ignore_changes = [user_data]
  }
}

resource "cloudflare_record" "main" {
  for_each = local.participants

  zone_id = var.cloudflare_zone_id
  name    = "${each.key}.${var.workshop_domain}"
  content = openstack_compute_instance_v2.workshop[each.key].access_ip_v4
  type    = "A"
  ttl     = 60
  proxied = false
}

resource "cloudflare_record" "code" {
  for_each = local.participants

  zone_id = var.cloudflare_zone_id
  name    = "code-${each.key}.${var.workshop_domain}"
  content = openstack_compute_instance_v2.workshop[each.key].access_ip_v4
  type    = "A"
  ttl     = 60
  proxied = false
}


resource "cloudflare_record" "services" {
  for_each = local.service_dns_records

  zone_id = var.cloudflare_zone_id
  name    = "${each.value.service}-${each.value.participant}.${var.workshop_domain}"
  content = openstack_compute_instance_v2.workshop[each.value.participant].access_ip_v4
  type    = "A"
  ttl     = 60
  proxied = false
}
