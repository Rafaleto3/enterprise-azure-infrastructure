variable "subscription_id" {
  description = "Disposable Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "location" {
  description = "Azure region; confirm resource availability and pricing"
  type        = string
  default     = "eastus"
}

variable "suffix" {
  description = "Unique 4-10 lowercase letters/digits appended to globally unique names"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{4,10}$", var.suffix))
    error_message = "Use 4-10 lowercase letters/digits."
  }
}

variable "confirm_lab_only" {
  description = "Explicit acknowledgement that this is an isolated, disposable authorized lab"
  type        = bool
  default     = false
  validation {
    condition     = var.confirm_lab_only
    error_message = "Set confirm_lab_only=true only after verifying the subscription, tenant, budget, and authorization."
  }
}


variable "ssh_public_key" {
  description = "OpenSSH public key content only; never enter the private key"
  type        = string
  validation {
    condition     = can(regex("^ssh-(rsa|ed25519) ", var.ssh_public_key))
    error_message = "Provide an OpenSSH RSA or ED25519 public key."
  }
}

variable "vm_size" {
  type        = string
  default     = "Standard_B2s"
  description = "Verify quota and price in your region"
}

variable "enable_explicit_egress" {
  type        = bool
  default     = false
  description = "Opt-in: attach a public IP for outbound only; the NSG denies unsolicited inbound"
}

variable "enable_private_endpoints" {
  type        = bool
  default     = true
  description = "Create private endpoints and DNS records for Blob Storage and Key Vault (billable)"
}
