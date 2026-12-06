# ============================== ACCOUNT A ==============================

# ---------- group1: CLI / programmatic only (no console password) ----------
resource "aws_iam_group" "group1" {
  provider = aws.account_a
  name     = "group1"
}

resource "aws_iam_user" "engine" {
  provider = aws.account_a
  name     = "engine"
}

resource "aws_iam_user" "ci" {
  provider = aws.account_a
  name     = "ci"
}

resource "aws_iam_group_membership" "group1" {
  provider = aws.account_a
  name     = "group1-members"
  group    = aws_iam_group.group1.name
  users    = [aws_iam_user.engine.name, aws_iam_user.ci.name]
}
# No login profile = no console access. Access keys are not created in
# Terraform on purpose (they would be saved in state) - see NOTES.md.

# ---------- group2: console + CLI ----------
resource "aws_iam_group" "group2" {
  provider = aws.account_a
  name     = "group2"
}

resource "aws_iam_user" "alice" {
  provider = aws.account_a
  name     = "alice"
}

resource "aws_iam_user" "bob" {
  provider = aws.account_a
  name     = "bob"
}

resource "aws_iam_group_membership" "group2" {
  provider = aws.account_a
  name     = "group2-members"
  group    = aws_iam_group.group2.name
  users    = [aws_iam_user.alice.name, aws_iam_user.bob.name]
}

# Login profile = console password (must be changed at first login)
resource "aws_iam_user_login_profile" "alice" {
  provider                = aws.account_a
  user                    = aws_iam_user.alice.name
  password_reset_required = true
}

resource "aws_iam_user_login_profile" "bob" {
  provider                = aws.account_a
  user                    = aws_iam_user.bob.name
  password_reset_required = true
}

# Lets group2 users change their own password
resource "aws_iam_group_policy_attachment" "group2_change_password" {
  provider   = aws.account_a
  group      = aws_iam_group.group2.name
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

# ---------- Trust policy for roleA and roleB: users of Account A ----------
data "aws_iam_policy_document" "trust_account_a" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_a_id}:root"]
    }
  }
}

# ---------- roleA: admin on everything except IAM ----------
resource "aws_iam_role" "roleA" {
  provider           = aws.account_a
  name               = "roleA"
  assume_role_policy = data.aws_iam_policy_document.trust_account_a.json
}

resource "aws_iam_role_policy" "roleA" {
  provider = aws.account_a
  name     = "admin-except-iam"
  role     = aws_iam_role.roleA.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      NotAction = "iam:*" # every action EXCEPT IAM actions
      Resource  = "*"
    }]
  })
}

# ---------- roleB: can ONLY assume roleC in Account B ----------
resource "aws_iam_role" "roleB" {
  provider           = aws.account_a
  name               = "roleB"
  assume_role_policy = data.aws_iam_policy_document.trust_account_a.json
}

resource "aws_iam_role_policy" "roleB" {
  provider = aws.account_a
  name     = "assume-roleC-only"
  role     = aws_iam_role.roleB.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:aws:iam::${local.account_b_id}:role/roleC"
    }]
  })
}

# ---------- Task 4: least-privilege policy for the ci user ----------
resource "aws_iam_user_policy" "ci" {
  provider = aws.account_a
  name     = "ci-least-privilege"
  user     = aws_iam_user.ci.name
  policy   = file("${path.module}/../task4-ci-policy/ci-policy.json")
}
