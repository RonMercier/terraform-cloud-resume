terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

# CloudFront metrics only exist in us-east-1
provider "aws" {
  alias  = "use1"
  region = "us-east-1"
}
