# Retrieve the latest standard Amazon Linux 2023 x86 AMI
data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Standardized configuration for SELVA application servers
resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-web-"
  description   = "Standardized SELVA application server"
  image_id      = data.aws_ssm_parameter.amazon_linux.value
  instance_type = var.instance_type

  update_default_version = true

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  # Automatically configure the website at startup
  user_data = filebase64("${path.module}/scripts/user-data.sh")

  # Require Instance Metadata Service Version 2
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # Configure encrypted root storage
  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  # Avoid unlimited CPU credit charges
  credit_specification {
    cpu_credits = "standard"
  }

  # Tag EC2 instances created from this template
  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "${var.project_name}-web"
      Project     = "SELVA"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Application = "WebInfrastructure"
    }
  }

  # Tag attached EBS volumes
  tag_specifications {
    resource_type = "volume"

    tags = {
      Name        = "${var.project_name}-web-storage"
      Project     = "SELVA"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }

  tags = {
    Name = "${var.project_name}-launch-template"
  }
}
