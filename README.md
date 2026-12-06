# DevOps Assignment — Arrise

Terraform solutions for the 5 tasks. Written answers are in **[NOTES.md](NOTES.md)**.

## Folder structure

```
modules/ec2-multi-instance/   Task 1 - reusable EC2 module (for_each from one map)
task1-ec2/                    Task 1 - uses the module to create 5 instances
                              Task 2 - backend.tf (S3 state + DynamoDB lock)
task2-state-backend/          Task 2 - creates the S3 bucket and DynamoDB table
task3-iam/                    Task 3 - IAM in Account A and Account B
task4-ci-policy/              Task 4 - least-privilege policy for the ci user
task5-bug-fix/                Task 5 - broken snippet + fixed version
```

## How to run

Credentials come from AWS CLI profiles. Nothing is hardcoded.

```bash
# 1. Create the state bucket + lock table (once)
cd task2-state-backend
terraform init && terraform apply

# 2. Create the 5 EC2 instances (uses the remote backend)
cd ../task1-ec2
terraform init && terraform apply
# The key pairs (key-web-01 ... key-db-01) must already exist in the region.

# 3. IAM for both accounts (needs profiles "account-a" and "account-b")
cd ../task3-iam
terraform init && terraform apply
```

## Validation

Every folder passes `terraform fmt` and `terraform validate`. The GitHub Actions workflow in `.github/workflows/validate.yml` runs both on every push.

```bash
terraform fmt -check -recursive
cd task1-ec2 && terraform init -backend=false && terraform validate
```

## Assumptions

- Region `us-east-1`. Account IDs `000000000000` (A) and `111111111111` (B) are the ones from the task.
- Bucket names must be globally unique; change them if they are taken.
