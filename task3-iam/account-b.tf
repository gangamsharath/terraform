# ============================== ACCOUNT B ==============================

resource "aws_s3_bucket" "shared" {
  provider = aws.account_b
  bucket   = local.bucket_name
}

# roleC trusts ONLY roleB's exact ARN (not the whole Account A)
data "aws_iam_policy_document" "roleC_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.roleB.arn]
    }
  }
}

resource "aws_iam_role" "roleC" {
  provider           = aws.account_b
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}

# Full access, but only to this one bucket
resource "aws_iam_role_policy" "roleC" {
  provider = aws.account_b
  name     = "one-bucket-full-access"
  role     = aws_iam_role.roleC.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:*"
      Resource = [
        aws_s3_bucket.shared.arn,        # the bucket (list, settings)
        "${aws_s3_bucket.shared.arn}/*", # the objects inside it
      ]
    }]
  })
}
