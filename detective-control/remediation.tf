resource "aws_iam_role" "remediation" {
  name = "rualo-s3-policy-remediation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ssm.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "remediation_policy" {
  name = "s3-policy-remediation-rualo"
  role = aws_iam_role.remediation.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetBucketPolicy",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
        ]
        Effect   = "Allow"
        Resource = "arn:aws:s3:::rualo-test-bucket-*"
      },
      {
        Action   = ["ssm:StartAutomationExecution", "ssm:GetAutomationExecution"]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}


resource "aws_config_remediation_configuration" "s3_remediation" {
  config_rule_name = aws_config_config_rule.s3_public_policy.name
  resource_type    = "AWS::S3::Bucket"
  target_type      = "SSM_DOCUMENT"
  target_id        = "AWSConfigRemediation-RemovePrincipalStarFromS3BucketPolicy"
  target_version   = "1"

  automatic = false

  parameter {
    name           = "BucketName"
    resource_value = "RESOURCE_ID"
  }

  parameter {
    name         = "AutomationAssumeRole"
    static_value = aws_iam_role.remediation.arn
  }

  depends_on = [aws_iam_role_policy.remediation_policy]

}
