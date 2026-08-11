terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Bucket and region are provided at init time:
  #   terraform init -backend-config="bucket=$TF_STATE_BUCKET" -backend-config="region=$AWS_REGION"
  backend "s3" {
    key          = "envs/dev/terraform.tfstate"
    use_lockfile = true
  }
}

provider "aws" {
  default_tags {
    tags = {
      Project     = "terraform-aws-oidc-starter"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

module "site" {
  source = "../../modules/static-site"

  # Bucket names are global — adjust to something unique to you.
  name = "oidc-starter-site-dev"
}

output "site_url" {
  value = "https://${module.site.distribution_domain}"
}
