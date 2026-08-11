# Bootstrap stack — run once with human credentials, then never again.
#
# Creates the Terraform state bucket, the GitHub OIDC provider, and the two CI
# roles. Everything after this deploys keylessly from GitHub Actions.

provider "aws" {
  region = var.aws_region
}

# --- State bucket -------------------------------------------------------------

resource "aws_s3_bucket" "tfstate" {
  bucket = var.state_bucket_name

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- OIDC provider + CI roles -------------------------------------------------

# Deploy permissions for the example workload (S3 + CloudFront). Extend this
# document as you add workloads — resist the urge to attach AdministratorAccess.
data "aws_iam_policy_document" "apply_deploy" {
  statement {
    sid = "ExampleWorkloadS3"
    actions = [
      "s3:CreateBucket",
      "s3:DeleteBucket",
      "s3:PutBucket*",
      "s3:GetBucket*",
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:PutEncryptionConfiguration",
      "s3:GetEncryptionConfiguration",
    ]
    resources = ["*"]
  }

  statement {
    sid = "ExampleWorkloadCloudFront"
    actions = [
      "cloudfront:CreateDistribution",
      "cloudfront:UpdateDistribution",
      "cloudfront:DeleteDistribution",
      "cloudfront:GetDistribution",
      "cloudfront:TagResource",
      "cloudfront:UntagResource",
      "cloudfront:CreateOriginAccessControl",
      "cloudfront:UpdateOriginAccessControl",
      "cloudfront:DeleteOriginAccessControl",
      "cloudfront:GetOriginAccessControl",
      "cloudfront:CreateInvalidation",
    ]
    resources = ["*"]
  }
}

module "github_oidc" {
  source = "../modules/github-oidc"

  github_org        = var.github_org
  github_repo       = var.github_repo
  state_bucket_arn  = aws_s3_bucket.tfstate.arn
  apply_policy_json = data.aws_iam_policy_document.apply_deploy.json
}
