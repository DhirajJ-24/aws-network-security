terraform {
  backend "s3" {
    bucket       = "aws-network-security-tfstate"
    key          = "terraform.tfstate"
    region       = "ap-south-2" # the bucket is in Hyderabad; resources are in Mumbai
    encrypt      = true
    use_lockfile = true # stops two runs from changing the state at once
  }
}
