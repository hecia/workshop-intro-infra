variable "participants" {
  type        = list(string)
  description = "List of participant first names (lowercase, no accents, no spaces)"

  validation {
    condition     = alltrue([for p in var.participants : can(regex("^[a-z][a-z0-9-]{0,19}$", p))])
    error_message = "Participant names must be lowercase alphanumeric (max 20 chars), start with a letter."
  }
}

variable "workshop_domain" {
  type        = string
  description = "Base domain for the workshop (e.g. workshop.example.com)"
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Cloudflare zone ID for the parent domain"
}

variable "cloudflare_api_token" {
  type        = string
  sensitive   = true
  description = "Cloudflare API token with DNS edit permissions"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for instructor access to all VPS"
}

variable "flavor_name" {
  type        = string
  default     = "d2-2"
  description = "OVH compute flavor (d2-2 = 2 vCPU, 2GB RAM)"
}

variable "image_name" {
  type        = string
  default     = "Ubuntu 24.04"
  description = "OS image name on OVH OpenStack"
}

variable "workshop_services" {
  type        = list(string)
  default     = ["cloud", "vault", "search", "monitor"]
  description = "Service prefixes to pre-create DNS records for (e.g. cloud-alice.workshop.domain)"
}
