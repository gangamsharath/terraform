# NOTES

## Task 1 — Which instance is protected, and why?

**`db-01`** (io2 volume) has `prevent_destroy = true`.

- It is the database server: its data cannot be rebuilt. The web, app and batch servers are stateless and can be recreated any time.
- With `prevent_destroy`, any `terraform destroy` or change that would replace `db-01` fails with an error.

**Why two resource blocks?** `prevent_destroy` must be a fixed `true`/`false`; Terraform does not allow it to come from a variable. So the one `instances` map is split in two: normal instances, and instances marked `protected = true`. Both blocks read from the same variable, so nothing is hardcoded.

## Task 2 — What happens today with local state?

**Today (local state):** each person has their own `terraform.tfstate` on their laptop, and there is no lock. If two people run `apply` at the same time:

- both read old state, so both may create the same resources → duplicates and orphaned resources;
- each saves a different state file → one person's changes are lost and the state no longer matches AWS.

**With the S3 + DynamoDB backend:**

- **One shared state** in S3, so everyone sees the same infrastructure. Versioning lets us roll back a bad state file.
- **Locking:** before `plan`/`apply`, Terraform writes a lock entry in DynamoDB. A second person gets `Error acquiring the state lock` and must wait until the first run finishes.

*Note: Terraform 1.10+ can also lock with S3 alone (`use_lockfile = true`). DynamoDB is used here as the task asked.*

## Task 3 — Answers

**1. Would I give `engine` and `ci` IAM users with access keys in production?**

No. Access keys never expire, so if one leaks (Git, logs, a laptop) an attacker can use it until someone notices. Instead:

- **ci** → OIDC (GitHub Actions / Bitbucket Pipelines) or the IAM role of the Jenkins agent. The pipeline gets **temporary** credentials from a role.
- **engine** (an application) → an IAM role attached to where it runs: EC2 instance profile, ECS task role, or EKS IRSA.
- **People** → IAM Identity Center (SSO) instead of IAM users.

That is also why this Terraform does not create access keys: they would be stored in the state file.

**2. Why trust roleB's ARN and not the whole Account A root?**

- Trusting **Account A root** means *any* user or role in Account A that is allowed `sts:AssumeRole` can get into roleC. For example, roleA is "admin except IAM", so it could assume roleC. Account B's safety then depends on Account A getting every policy right.
- Trusting **only `arn:aws:iam::000000000000:role/roleB`** means only roleB can get in. Both sides must agree: Account A lets roleB assume roleC, and Account B trusts only roleB.

## Task 4 — What I deliberately left out of the ci policy

The policy gives only what a pipeline needs: push to one ECR repo, deploy one ECS service, read one S3 bucket.

| Left out | Why |
| --- | --- |
| `ecr:*`, delete image/repo, image pull | The pipeline only pushes. |
| `ecs:CreateService`, `DeleteService`, `RunTask`, other services | It only updates **one** existing service. |
| `iam:PassRole` on any role | Allowed **only** for the app's two task roles, and only to ECS. Otherwise ci could attach an admin role to a task = privilege escalation. |
| `s3:PutObject`, `DeleteObject`, other buckets | Read-only on the artifacts bucket. |
| Wildcards like `"Action": "*"` | Least privilege. |

`ecr:GetAuthorizationToken` and `ecs:RegisterTaskDefinition` use `"Resource": "*"` because AWS does not support restricting them to one resource. That is safe: registering a task definition does not run anything. It only goes live through `UpdateService`, which is limited to one service.

## Task 5 — Why it was failing

**Bug 1 — trust policy (the actual failure):**
The principal was `arn:aws:iam::000000000000:user/roleB`. roleB is a **role**, not a user, so the ARN must be `...:role/roleB`. No user called roleB exists, so AWS rejects the trust policy ("Invalid principal"). Even if such a user existed, it would trust the wrong identity and roleB would get Access Denied.

**Bug 2 — permissions policy:**
`"Resource": "*"` gave `s3:*` on **every bucket** in Account B, not one named bucket. Fixed by listing the bucket ARN (for bucket actions) and `bucket/*` (for objects).

*Reminder: cross-account access needs both sides. roleB must also have permission to assume roleC (done in Task 3).*
