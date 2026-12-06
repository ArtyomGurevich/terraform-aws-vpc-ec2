variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
  validation {
    condition     = can(regex("^t[23]\\.(nano|micro|small|medium|large)$", var.instance_type))
    error_message = "Only t2/t3 instance types (nano to large) are allowed for cost control."
  }
}

variable "subnet_id" {
  description = "Subnet ID where the EC2 instance will be launched"
  type        = string
}

variable "security_group_ids" {
  type = list(string)
}

variable "common_tags" {
  type    = map(string)
  default = { ManagedBy = "Terraform" }
}
variable "ami_id" {
  description = "AMI ID for the EC2 instance. Use a real Ubuntu AMI for AWS, or a LocalStack mock AMI for local testing."
  type        = string
  default     = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 mock, widely supported by LocalStack
}
variable "enable_detailed_monitoring" {
  description = "Enable detailed monitoring for the EC2 instance. Set to false for LocalStack."
  type        = bool
  default     = true
}
