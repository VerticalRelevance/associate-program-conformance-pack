locals {
  bucket_names = toset(["rualo-test-bucket-01", "rualo-test-bucket-02"])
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

output "bucket_names" {
  value = keys(aws_s3_bucket.public)
}
