terraform {
  required_version = "~> 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region                      = var.aws_region
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true
}

resource "aws_security_group" "web" {
  #checkov:skip=CKV_AWS_24: "SSH open for demo purposes; restricted in production."
  name        = "${var.project_name}-dev-web-sg"
  description = "Allow SSH inbound and all outbound"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP outbound"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-dev-web-sg"
  })
}

module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  environment        = "dev"
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  common_tags        = var.common_tags
}

module "ec2" {
  source = "../../modules/ec2"

  project_name               = var.project_name
  environment                = "dev"
  instance_type              = var.instance_type
  subnet_id                  = module.vpc.public_subnet_ids[0]
  security_group_ids         = [aws_security_group.web.id]
  common_tags                = var.common_tags
  enable_detailed_monitoring = var.enable_detailed_monitoring
}
