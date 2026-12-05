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

variable "vpc_id" {
  type        = string
  description = "The vpc id for resources"
}
