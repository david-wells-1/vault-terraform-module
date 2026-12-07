variable "account" {
  type        = string
  description = "The aws account id"
}

variable "ami" {
  type        = string
  description = "ami to be used for the vault instance"
}

variable "associate_public_ip_address" {
  type        = bool
  description = "Assign a public IP address to an EC2 instance at launch"
  default     = false
}

variable "aws_instance_type" {
  type        = string
  description = "The ec2 instance type"
  default     = "t3.medium"
}

variable "deletion_window_in_days" {
  type        = number
  description = "days until kms key is deleted"
  default     = 7
}

variable "domain_name" {
  type        = string
  description = "The domain name to be used for vault connectivity"
}

variable "enable_deletion_protection" {
  type        = bool
  description = "enable deletion protection"
  default     = false
}

variable "hosted_zone_id" {
  type        = string
  description = "The Route53 zone hosting records"
}

variable "ingress_cidrs" {
  type        = list(string)
  description = "Alllowed cidr ranges to connect to vault"
}

variable "instance_subnet_id" {
  type        = string
  description = "The subnet the instance is placed in"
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

variable "recovery_window_in_days" {
  type        = number
  description = "Recovery windows for secrets manager"
  default     = 0
}

variable "region" {
  type        = string
  description = "The AWS region"
}

variable "root_volume_size" {
  type        = number
  description = "Size of the root volume"
  default     = 20
}

variable "ssh_public_key" {
  type        = string
  description = "Public key material"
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

variable "vault_version" {
  type        = string
  description = "Vault version to be installed"
}

variable "vpc_id" {
  type        = string
  description = "The vpc id for resources"
}