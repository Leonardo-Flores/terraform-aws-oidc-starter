# terraform-aws-oidc-starter

**Production-grade AWS + Terraform starter with keyless GitHub Actions deploys.**
Zero static credentials, plan-on-PR with least privilege, protected applies on `main`.

![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.10-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-provider%20~%3E%206.0-FF9900?logo=amazonwebservices&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

## Why this exists

Most Terraform + GitHub Actions setups still store long-lived AWS access keys as repository
secrets. Those keys never expire, leak in logs, and grant the same power to a PR from a fork
as to a merge on `main`.

This template uses **GitHub's OIDC provider** to issue short-lived credentials per workflow
run, with IAM trust policies that pin *which repo, which event, and which branch* can assume
*which role*:

| Role | Assumed by | Trust condition (`sub` claim) | Permissions |
|---|---|---|---|
| `gha-plan` | `terraform plan` on pull requests | `repo:ORG/REPO:pull_request` | `ReadOnlyAccess` + state bucket |
| `gha-apply` | `terraform apply` on `main` | `repo:ORG/REPO:ref:refs/heads/main` | scoped deploy policy |

A PR can *read* your infrastructure to produce a plan. Only a merge to `main` can *change* it.
No secrets to rotate, no keys to leak — ever.

## What you get

```
.
├── bootstrap/              # Run once: state bucket + OIDC provider + CI roles
├── modules/
│   ├── github-oidc/        # OIDC provider + plan/apply roles with pinned trust policies
│   └── static-site/        # Example workload: S3 + CloudFront (Origin Access Control)
├── envs/
│   ├── dev/                # terraform init -backend-config=backend.hcl
│   └── prod/
└── .github/workflows/
    ├── plan.yml            # PR → fmt, validate, plan (posted as a PR comment)
    └── apply.yml           # main → apply, gated by a GitHub Environment
```

- **State backend**: S3 with versioning, encryption, and native lockfile locking
  (Terraform ≥ 1.10 — no DynamoDB table needed).
- **Two CI roles, not one**: the PR role physically cannot mutate infrastructure.
- **Multi-env layout**: `envs/dev` and `envs/prod` share modules, diverge only in config.
- **Plan as a PR comment**: reviewers see the diff without opening Actions logs.
- **Environment protection**: `apply` runs in the `production` GitHub Environment, so you
  can require manual approval before any change hits AWS.

## How the keyless flow works

```mermaid
sequenceDiagram
    participant GH as GitHub Actions
    participant IDP as GitHub OIDC Provider
    participant STS as AWS STS
    participant AWS as AWS APIs

    GH->>IDP: request OIDC token (id-token: write)
    IDP-->>GH: JWT (sub = repo:org/repo:ref:refs/heads/main)
    GH->>STS: AssumeRoleWithWebIdentity(role, JWT)
    STS->>STS: validate issuer, audience, sub against trust policy
    STS-->>GH: temporary credentials (~1h)
    GH->>AWS: terraform plan / apply
```

## Quickstart

**1. Use this template**, then clone your new repo.

**2. Bootstrap** (one-time, with your own AWS credentials — the last time you'll ever use them):

```bash
cd bootstrap
terraform init
terraform apply \
  -var github_org=YOUR_GITHUB_USER_OR_ORG \
  -var github_repo=YOUR_REPO_NAME \
  -var state_bucket_name=YOUR-UNIQUE-STATE-BUCKET
```

Outputs: the two role ARNs and the state bucket name.

**3. Configure the repo** → Settings → Secrets and variables → Actions → **Variables**:

| Variable | Value |
|---|---|
| `AWS_REGION` | e.g. `us-east-1` |
| `PLAN_ROLE_ARN` | from bootstrap output |
| `APPLY_ROLE_ARN` | from bootstrap output |
| `TF_STATE_BUCKET` | from bootstrap output |

**4. Create the `production` Environment** (Settings → Environments) and add required
reviewers if you want manual approval before applies.

**5. Ship something.** Edit `envs/dev`, open a PR — the plan appears as a comment.
Merge — the apply runs. The example workload deploys a static site behind CloudFront.

## Security model, in depth

- **Audience pinning**: trust policies require `aud = sts.amazonaws.com`.
- **Subject pinning**: the `sub` claim encodes repo + event + ref. The apply role only
  trusts `refs/heads/main`; a PR (even from a fork with a stolen workflow) presents
  `pull_request` and is rejected.
- **No `*` in trust**: roles trust one OIDC provider and one repository. Adding repos is
  an explicit, reviewed change in `bootstrap/`.
- **Blast-radius control**: the apply role ships with a scoped policy for the example
  workload. Extend it per-workload instead of reaching for `AdministratorAccess`.
- **State isolation**: each env keys its state under a separate prefix
  (`envs/dev/terraform.tfstate`), locked via S3 lockfiles.

## Costs

Everything here fits in the AWS free tier or rounds to zero: an S3 state bucket, IAM
resources (free), and the example site (S3 + CloudFront pennies). Destroy the example
workload with `terraform destroy` in `envs/*` when you're done.

## Roadmap

- [ ] `tflint` + `checkov` in the PR pipeline
- [ ] Drift detection on a schedule
- [ ] Terragrunt-free multi-account pattern (org accounts via `assume_role`)

## License

[MIT](./LICENSE)
