locals {
  bucket_names = toset(["rualo-test-bucket-01", "rualo-test-bucket-02"])
}

resource "aws_s3_bucket" "public" {
  # get name
  for_each = local.bucket_names
  # assign name
  bucket = each.value
}

# resource "aws_s3_bucket_public_access_block" "public" {
#   for_each = aws_s3_bucket.public
#   bucket   = each.value.id

#   block_public_acls       = false
#   block_public_policy     = false
#   restrict_public_buckets = false
# }


# resource "aws_s3_bucket_policy" "public" {
#   for_each = aws_s3_bucket.public
#   bucket   = each.value.id

#   policy = jsonencode({
#     Version = "2012-10-17",
#     Statement = [
#       {
#         Sid       = "AllowPublicRead",
#         Effect    = "Allow",
#         Principal = "*",
#         Action    = "s3:GetObject"
#         Resource  = "${each.value.arn}/*"
#       }
#     ]
#   })
# }

output "bucket_names" {
  value = keys(aws_s3_bucket.public)
}
