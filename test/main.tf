locals {
  bucket_names = toset(["rualo-test-bucket-01", "rualo-test-bucket-02", "rualo-test-bucket-03"])
}

resource "aws_s3_bucket" "public" {
  # get name
  for_each = local.bucket_names
  # assign name
  bucket = each.value

  tags = {
    "Name" = "rualo"
  }
}

resource "aws_s3_bucket_public_access_block" "public" {
  bucket                  = aws_s3_bucket.public["rualo-test-bucket-02"].id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "test_public_policy" {
  bucket = aws_s3_bucket.public["rualo-test-bucket-02"].id

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "TestPublicPolicy",
        "Effect" : "Allow",
        "Principal" : "*",
        "Action" : "s3:GetObject",
        "Resource" : "arn:aws:s3:::rualo-test-bucket-02/config-test/*"
      }
    ]
  })
  depends_on = [aws_s3_bucket_public_access_block.public]
}

output "bucket_names" {
  value = keys(aws_s3_bucket.public)
}
