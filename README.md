# Terraform AWS VPC + EC2 Baseline

![Terraform](https://img.shields.io/badge/Terraform-1.9+-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-VPC%20%7C%20EC2%20%7C%20IAM-FF9900?logo=amazonaws&logoColor=white)
![LocalStack](https://img.shields.io/badge/Tested%20with-LocalStack-4B32C3)
![CI](https://github.com/ArtyomGurevich/terraform-aws-vpc-ec2/actions/workflows/ci.yml/badge.svg)

A production-oriented Terraform project that provisions AWS networking and compute resources using a modular Infrastructure-as-Code approach. The project is fully testable using LocalStack, enabling validation without requiring an AWS account.

---

## Features

- Modular Terraform architecture
- VPC with public and private subnets
- Internet Gateway and routing
- Security Groups
- EC2 instance with IAM Role and Instance Profile
- Linux hardening via user-data
- LocalStack integration
- GitHub Actions CI pipeline
- Checkov security scanning
- Terraform state management and drift recovery documentation

---

## Architecture

```text
VPC
├── Public Subnet A
├── Public Subnet B
├── Private Subnet A
├── Private Subnet B
├── Internet Gateway
└── Route Tables

EC2 Instance
└── IAM Role
```

---

## Project Structure

```text
terraform-aws-vpc-ec2/
├── modules/
│   ├── vpc/
│   └── ec2/
├── environments/
│   └── dev/
├── .github/
│   └── workflows/
│       └── ci.yml
├── awslocal-verification.png
└── README.md
```

---

## Technologies

- Terraform
- AWS
- LocalStack
- GitHub Actions
- Docker
- Checkov
- TFLint

---

## Quick Start

### Prerequisites

- **Terraform >= 1.9** 
  *(Note for Arch Linux users: install via `sudo pacman -S terraform`)*
- **Docker** running on your system.
- **AWS CLI** (Required for `awslocal` to work). 
  *(Note for Arch Linux users: install via `sudo pacman -S aws-cli`)*
- **terraform-local** (the `tflocal` wrapper):
- **awscli-local** (the awslocal wrapper for easy LocalStack verification)


Install terraform-local:

```bash
pipx install terraform-local
```


Install awscli-local

```bash
pipx install awscli-local
```

LocalStack Account & Auth Token: LocalStack requires an authentication token to run.

    Create a free account at localstack.cloud.

    Navigate to "Auth Tokens" in your dashboard and copy your token.

    

---

### Start LocalStack

```bash
# Export your token (replace with your actual token)
export LOCALSTACK_AUTH_TOKEN="your_token_here"

docker run -d \
  --name localstack \
  -p 4566:4566 \
  -e LOCALSTACK_AUTH_TOKEN=$LOCALSTACK_AUTH_TOKEN \
  localstack/localstack:latest
```

---

### Deploy Infrastructure

```bash
cd environments/dev

tflocal init

tflocal apply -auto-approve
```

---

### Verify Infrastructure

Query the LocalStack environment to verify that the EC2 instance was successfully created:

```bash
awslocal ec2 describe-instances \
  --region us-east-1 \
  --filters Name=instance-state-name,Values=running \
  --query "Reservations[].Instances[].{ID:InstanceId,State:State.Name,Type:InstanceType,Name:Tags[?Key=='Name'].Value|[0]}" \
  --output table
```

Expected output:

![awslocal verification](awslocal-verification.png)

*Example showing the EC2 instance successfully running inside LocalStack.*

---

## Security Considerations

This project demonstrates several security best practices:

- IMDSv2 enforcement via `metadata_options`
- IAM Role attached through Instance Profile
- Linux hardening through custom `user-data.sh`
- Security scanning using Checkov
- Configuration validation through TFLint

> **Note:** SSH access (`0.0.0.0/0`) is intentionally open for demonstration purposes. In production environments, access should be restricted to trusted administrative networks or VPN endpoints.

---

## CI/CD Pipeline

The GitHub Actions workflow performs:

### Static Analysis

- terraform fmt
- terraform validate
- tflint
- Checkov security scan

### Integration Testing

- Starts LocalStack
- Deploys infrastructure using `tflocal`
- Verifies EC2 instance creation
- Destroys infrastructure after testing

This ensures that every commit is validated against a working AWS-compatible environment.

---

## Key Learning Outcomes

This project demonstrates:

- Infrastructure as Code using Terraform
- AWS networking fundamentals
- Modular infrastructure design
- Security hardening practices
- CI/CD automation
- Local cloud emulation using LocalStack
- Terraform state management and drift recovery
- Infrastructure validation without requiring a live AWS account

---

## Troubleshooting

### AMI Data Source

LocalStack has limited support for AMI discovery. The AMI is injected through variables to maintain compatibility with both LocalStack and AWS.

### Root Block Device

LocalStack does not fully emulate root volume customization. The related Terraform block can be enabled when deploying to real AWS.

### State Drift

When LocalStack is recreated, resources may disappear while Terraform state remains.

Re-import resources:

```bash
tflocal import <resource> <id>
```

---

## Future Improvements

- Remote state backend using S3 and DynamoDB
- Multi-environment support (dev/staging/prod)
- Additional security controls
- Automated cost estimation
- Infrastructure monitoring integration

---

## Author

**José Luis Hernández Ferrando**  
DevOps Engineer

- GitHub: https://github.com/ArtyomGurevich
- LinkedIn: https://www.linkedin.com/in/jose-luis-hernández-ferrando-87631b3a8

Specialized in Linux Administration, Proxmox Virtualization, Monitoring, Infrastructure Automation, and CI/CD.
