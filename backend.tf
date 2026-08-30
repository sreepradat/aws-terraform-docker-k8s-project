terraform {
  backend "s3" {
    bucket         = "sreeprada-terraform-state-bucket-2026"
    key            = "global/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
}