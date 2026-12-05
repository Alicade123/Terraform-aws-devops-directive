terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>3.0"
    }
  }

}

provider "aws" {
  region = "us-east-1"

  endpoints {
    ec2 = "https://127.0.0.1:9297"
    s3  = "https://127.0.0.1:9297"
  }

  s3_force_path_style         = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}

resource "aws_s3_bucket" "example" {
  bucket = "tfs3alicadebucket"
}
