# Task 2: remote state in S3 + locking with DynamoDB.
# Create the bucket and table first with ../task2-state-backend.
terraform {
  backend "s3" {
    bucket         = "sharath-terraform-state-demo" # change to your bucket name
    key            = "task1-ec2/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
