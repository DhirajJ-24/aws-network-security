provider "aws" {
  region = var.aws_region

  # Added automatically to every resource that supports tags
  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "terraform"
    }
  }
}
