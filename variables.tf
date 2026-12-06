variable "host_port" {
  description = "Host port (bound to 127.0.0.1) for the Flask app."
  type        = number
  default     = 8080
}

# Optional: only needed behind a corporate/TLS-intercepting proxy.
variable "build_args" {
  description = "Extra docker build args (e.g. HTTPS_PROXY)."
  type        = map(string)
  default     = {}
}

variable "build_network_mode" {
  description = "Network mode used during image build."
  type        = string
  default     = "default"
}
