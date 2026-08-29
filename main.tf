terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 5.0"
        }
    }
}

provider "aws" {
    region = "ap-south-1"
}

resource "aws_s3_bucket" "first_bucket" {
    bucket = "sreeprada-terraform-first-bucket-2026"

    tags = {
        Name        = "FirstTerraformBucket"
        Environment = "learning" 
    }
}