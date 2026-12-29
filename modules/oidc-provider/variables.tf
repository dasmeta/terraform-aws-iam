variable "issuer_url" {
  description = "Exact HTTPS issuer URL from the token's iss claim, including any path."
  type        = string
  nullable    = false

  validation {
    # Validate the authority independently of the path so a path cannot hide an invalid host.
    condition = (
      length(var.issuer_url) <= 255 &&
      can(regex("^https://[a-zA-Z0-9.-]+(/([a-zA-Z0-9._~!$&'()*+,;=:@/-]|%[0-9a-fA-F]{2})*)?$", var.issuer_url)) &&
      alltrue([
        for label in split(".", split("/", trimprefix(var.issuer_url, "https://"))[0]) :
        can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$", label))
      ])
    )
    error_message = "Use an HTTPS issuer of up to 255 characters with a DNS hostname and optional path, without credentials, port, query or fragment."
  }
}

variable "client_id_list" {
  description = "Explicit set of allowed client IDs (audiences)."
  type        = set(string)
  nullable    = false

  validation {
    condition = (
      length(var.client_id_list) >= 1 && length(var.client_id_list) <= 100 &&
      alltrue([
        for id in var.client_id_list :
        id == null ? false : length(id) >= 1 && length(id) <= 255 && trimspace(id) == id
      ])
    )
    error_message = "Supply 1–100 distinct client IDs of 1–255 characters without leading or trailing whitespace."
  }
}

variable "thumbprint_list" {
  description = "Optional certificate thumbprints. Omit to let IAM retrieve the thumbprint on creation."
  type        = list(string)
  default     = null

  validation {
    condition = var.thumbprint_list == null ? true : (
      length(var.thumbprint_list) >= 1 && length(var.thumbprint_list) <= 5 &&
      alltrue([for value in var.thumbprint_list : can(regex("^[a-fA-F0-9]{40}$", value))])
    )
    error_message = "Omit thumbprint_list or provide 1–5 SHA-1 certificate thumbprints of 40 hexadecimal digits each."
  }
}

variable "tags" {
  description = "Tags for the IAM OIDC provider."
  type        = map(string)
  default     = {}
  nullable    = false
}
