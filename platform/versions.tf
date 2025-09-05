terraform {
  required_version = ">= 1.12.2"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.54.0"
    }
  }

  backend "s3" {
    bucket    = "tf-agent"
    key       = "dev/tf-agent.tfstate"
    region    = "us-west-2"
    encrypt   = true
  }
}
