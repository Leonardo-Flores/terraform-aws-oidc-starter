variable "name" {
  description = "Name prefix for the site resources (also the bucket name — must be globally unique)."
  type        = string
}

variable "default_root_object" {
  description = "Object served at the distribution root."
  type        = string
  default     = "index.html"
}
