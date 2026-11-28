# AWS DevSecOps Automation

![Pipeline](https://github.com/anushkaasinha/aws-devsecops-automation/actions/workflows/pipeline.yml/badge.svg)

Secure AWS infrastructure defined as code with Terraform, plus a CI/CD pipeline that scans the infrastructure, the container image, and the repository for security problems on every push.

## What this project demonstrates

- **Infrastructure as Code:** a VPC, subnet, EC2 instance, IAM role, and S3 bucket, all in Terraform.
- **Least-privilege IAM:** the EC2 role can only read and write one specific bucket.
- **Secure defaults:** no SSH, IMDSv2 enforced, encrypted disk, private and versioned S3 bucket.
- **Shift-left security:** misconfigurations, vulnerable images, and leaked secrets are caught in CI before anything is deployed.

## Architecture

```mermaid
flowchart LR
    Dev[Developer push] --> GH[GitHub Actions]
    GH --> TF[terraform fmt and validate]
    GH --> CK[Checkov IaC scan]
    GH --> TR[Docker build and Trivy scan]
    GH --> GL[Gitleaks secret scan]

    subgraph AWS
        subgraph VPC
            EC2[EC2 instance - no inbound ports]
        end
        IAM[IAM role - least privilege]
        S3[(S3 bucket - private, encrypted, versioned)]
        SSM[Systems Manager Session Manager]
    end

    IAM --> EC2
    EC2 --> S3
    Admin[Admin] --> SSM --> EC2
```

## Tech stack

| Area | Tools |
|---|---|
| Cloud | AWS (VPC, EC2, IAM, S3, Systems Manager) |
| IaC | Terraform |
| Containers | Docker, Python (Flask, Gunicorn) |
| CI/CD | GitHub Actions |
| Security scanning | Checkov, Trivy, Gitleaks, Dependabot |

## Security decisions

| Decision | Why |
|---|---|
| No inbound security group rules, no SSH | Nothing to brute-force. Admin access goes through SSM Session Manager and is logged in AWS. |
| IAM role scoped to one bucket and four actions | Limits the blast radius if the instance is compromised. |
| IMDSv2 required | Stops metadata credential theft through SSRF. |
| Encrypted EBS volume and S3 (AES256) | Data at rest is always encrypted. |
| S3 public access fully blocked, versioning on | No accidental public exposure, and objects can be recovered. |
| Default VPC security group locked down | Prevents resources from silently inheriting open rules. |
| Container runs as non-root | Reduces damage from a container escape. |
| Egress limited to port 443 | Instance can only talk HTTPS (needed for SSM and updates). |

### Known trade-offs

These are documented in the code with `checkov:skip` comments and a reason:

- The instance has a public IP so SSM works without a NAT gateway or VPC endpoints (which cost money). A production setup would use a private subnet plus VPC endpoints.
- VPC flow logs, S3 access logging, and KMS keys are skipped to keep the demo free. Production would enable them.

## Pipeline

Every push to `main` and every pull request runs four jobs:

1. **Terraform:** `fmt -check`, `init`, and `validate`.
2. **Checkov:** scans the Terraform for misconfigurations.
3. **Trivy:** builds the Docker image and fails on fixable HIGH or CRITICAL vulnerabilities.
4. **Gitleaks:** scans the full git history for leaked secrets.

Dependabot also opens weekly PRs for outdated dependencies.

## Project structure

```
.
├── terraform/          # VPC, EC2, IAM, S3, security group
├── app/                # Small Flask service and Dockerfile
├── .github/
│   ├── workflows/      # CI/CD pipeline
│   └── dependabot.yml
└── docs/               # Screenshots
```

## Run it yourself

Requirements: Terraform 1.5+, AWS CLI configured, Docker.

```bash
# Infrastructure
cd terraform
terraform init
terraform plan
terraform apply

# Connect to the instance (no SSH needed)
aws ssm start-session --target $(terraform output -raw instance_id)

# Always clean up to avoid charges
terraform destroy
```

```bash
# Run the app locally
cd app
docker build -t devsecops-app .
docker run -p 8080:8080 devsecops-app
curl localhost:8080/health
```

## Screenshots

Add these to `docs/` and link them here:

- Passing GitHub Actions run
- `terraform apply` output
- EC2 and IAM role in the AWS console
- Trivy and Checkov scan results

## What I would add next

- Remote Terraform state in S3 with DynamoDB locking
- Private subnet with VPC endpoints instead of a public IP
- GitHub OIDC to AWS for a `terraform plan` job without long-lived keys
- Image push to Amazon ECR and a deploy step
