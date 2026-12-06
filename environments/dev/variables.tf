# ============================================================
# Environment: dev
# Variables de entrada para el entorno de desarrollo.
# Los valores concretos se definen en terraform.tfvars.
# ============================================================

variable "aws_region" {
  description = "AWS region where resources will be provisioned"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-gov)?-[a-z]+-\\d{1}$", var.aws_region))
    error_message = "aws_region must be a valid AWS region identifier (e.g., us-east-1, eu-west-2)."
  }
}

variable "project_name" {
  description = "Short project name used as a prefix for all resource names"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name must be 3-20 characters, lowercase letters, digits, or hyphens only."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (must be a valid IPv4 CIDR)"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && can(regex("^\\d{1,3}(\\.\\d{1,3}){3}/\\d{1,2}$", var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block (e.g., 10.0.0.0/16)."
  }

  validation {
    condition     = tonumber(split("/", var.vpc_cidr)[1]) <= 24
    error_message = "vpc_cidr prefix must be /24 or larger (e.g., /16) to leave room for public and private subnets."
  }
}

variable "availability_zones" {
  description = "List of Availability Zones for subnet placement (must belong to aws_region)"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 1 && length(var.availability_zones) <= 3
    error_message = "Provide between 1 and 3 Availability Zones."
  }

  validation {
    condition     = alltrue([for az in var.availability_zones : can(regex("^[a-z]{2}(-gov)?-[a-z]+-\\d[a-z]$", az))])
    error_message = "Each Availability Zone must look like us-east-1a, eu-west-2b, etc."
  }
}

variable "instance_type" {
  description = "EC2 instance type (restricted to t2/t3 nano-large for cost control)"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^t[23]\\.(nano|micro|small|medium|large)$", var.instance_type))
    error_message = "instance_type must be one of: t2/t3 nano, micro, small, medium, or large."
  }
}

variable "common_tags" {
  description = "Tags applied to every resource created by this environment"
  type        = map(string)
  default = {
    ManagedBy   = "Terraform"
    Project     = "terraform-aws-vpc-ec2"
    Environment = "dev"
    Owner       = "Jose Luis Hernandez Ferrando"
  }

  validation {
    condition     = contains(keys(var.common_tags), "Project") && contains(keys(var.common_tags), "ManagedBy")
    error_message = "common_tags must include at least the 'Project' and 'ManagedBy' keys."
  }
}
variable "enable_detailed_monitoring" {
  description = "Enable detailed monitoring for EC2. Set to false for LocalStack."
  type        = bool
  default     = false
}
