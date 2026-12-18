provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "SELVA"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Application = "WebInfrastructure"
    }
  }
}
