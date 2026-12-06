# ============================================================
# Module: EC2
# Creates an IAM role, an instance profile, and an EC2 instance.
#
# LocalStack note:
#   - The AMI is injected via var.ami_id (instead of a data
#     source) because LocalStack does not support filtering
#     AMIs by owner ID the same way AWS does.
#   - root_block_device is commented out because LocalStack's
#     EC2 emulation does not fully support the attribute flow
#     (DescribeInstanceCreditSpecifications / ModifyInstanceAttribute).
#     Uncomment it for real AWS deployments.
# ============================================================
terraform {
  required_version = "~> 1.9"
}


resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-${var.environment}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = var.common_tags
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_instance" "web" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.security_group_ids
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

  user_data = templatefile("${path.module}/templates/user-data.sh", {
    environment = var.environment
  })

  # ----------------------------------------------------------
  # LocalStack: root_block_device is disabled. Uncomment for
  # real AWS deployments (encrypted gp3 root volume, 8 GiB).
  # ----------------------------------------------------------
  # root_block_device {
  #   volume_size = 8
  #   volume_type = "gp3"
  #   encrypted   = true
  # }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-web"
  })
}
