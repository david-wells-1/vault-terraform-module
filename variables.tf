variable "domain_name" {
  type        = string
  description = "The domain name to be used for Vault connectivity"
}

variable "enable_deletion_protection" {
  type        = bool
  description = "enable loadbalancer deletion protection"
  default     = false
}

variable "hosted_zone_id" {
  type        = string
  description = "The Route53 zone hosting records"
}

variable "internal_lb" {
  type        = bool
  description = "Create internal loadbalancer"
  default     = false
}

variable "name" {
  type        = string
  description = "The name for resources"
  default     = "vault"
}

variable "region" {
  type        = string
  description = "The AWS region"
  default     = "eu-west-2"
}

variable "ssl_policy" {
  type        = string
  description = "Name of the SSL Policy for the listener"
  default     = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
}

variable "subnets" {
  type        = list(string)
  description = "List of subnet IDs to attach to the LB"
}

variable "vpc_id" {
  type        = string
  description = "The vpc id for resources"
}