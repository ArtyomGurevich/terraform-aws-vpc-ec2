![CI](https://github.com/ArtyomGurevich/terraform-aws-vpc-ec2/actions/workflows/ci.yml/badge.svg)

Terraform AWS VPC + EC2 Baseline

https://img.shields.io/badge/Terraform-1.9+-7B42BC?logo=terraform&logoColor=white https://img.shields.io/badge/AWS-VPC%20%7C%20EC2%20%7C%20IAM-FF9900?logo=amazonaws&logoColor=white https://img.shields.io/badge/Tested%20with-LocalStack-4B32C3

A production-oriented Terraform project that provisions AWS networking and compute resources using a modular Infrastructure-as-Code approach. The project is fully testable using LocalStack, enabling validation without requiring an AWS account.
Features

    Modular Terraform architecture
    VPC with public and private subnets
    Internet Gateway and routing
    Security Groups
    EC2 instance with IAM Role
    Linux hardening via user-data
    LocalStack integration
    GitHub Actions CI pipeline
    Checkov security scanning

Architecture

VPC
├── Public Subnet A
├── Public Subnet B
├── Private Subnet A
├── Private Subnet B
├── Internet Gateway
└── Route Tables

EC2 Instance
└── IAM Role

Project Structure

terraform-aws-vpc-ec2/
├── modules/
│   ├── vpc/
│   └── ec2/
├── environments/
│   └── dev/
└── .github/
    └── workflows/

Technologies

    Terraform
    AWS
    LocalStack
    GitHub Actions
    Docker
    Checkov

Quick Start
Prerequisites

    Terraform >= 1.9
    Docker
    LocalStack
    terraform-local (tflocal)

Start LocalStack

docker run -d \
  --name localstack \
  -p 4566:4566 \
  -e LOCALSTACK_AUTH_TOKEN=$LOCALSTACK_AUTH_TOKEN \
  localstack/localstack:latest

Deploy

cd environments/dev

tflocal init
tflocal apply -auto-approve

Verify

awslocal ec2 describe-instances \
  --region us-east-1 \
  --output table
  
https://awslocal-verification.png/
(Screenshot of the awslocal table showing the running instance)

Key Learning Outcomes

This project demonstrates:

    Infrastructure as Code using Terraform
    AWS networking fundamentals
    Modular infrastructure design
    Security hardening practices
    CI/CD automation
    Local cloud emulation using LocalStack
    Terraform state management and drift recovery

Troubleshooting
AMI Data Source

LocalStack has limited support for AMI discovery. The AMI is injected through variables to maintain compatibility with both LocalStack and AWS.
Root Block Device

LocalStack does not fully emulate root volume customization. The related Terraform block can be enabled when deploying to real AWS.
State Drift

When LocalStack is recreated, resources disappear but Terraform state remains.

Re-import resources:

tflocal import <resource> <id>

Author

José Luis Hernández Ferrando

DevOps Engineer

    GitHub: https://github.com/tu-usuario
    LinkedIn: https://www.linkedin.com/in/jose-luis-hernández-ferrando-87631b3a8
