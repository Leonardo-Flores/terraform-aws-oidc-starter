terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    key          = "envs/prod/terraform.tfstate"
    use_lockfile = true
  }
}

provider "aws" {
  default_tags {
    tags = {
      Project     = "terraform-aws-oidc-starter"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

module "site" {
  source = "../../modules/static-site"

  name = "oidc-starter-site-prod"
}

output "site_url" {
  value = "https://${module.site.distribution_domain}"
}
