resource "aws_config_config_rule" "s3_public_policy" {
  name        = "s3-public-policy-off"
  description = "Checks whether S3 buckets have public bucket policies"

  # which resources can trigger eval for the rule
  scope {
    compliance_resource_types = ["AWS::S3::Bucket"]
  }

  source {
    owner             = "CUSTOM_LAMBDA"
    source_identifier = aws_lambda_function.lambda.arn

    # type of notif that triggers Config to run an eval
    source_detail {
      event_source = "aws.config"
      message_type = "ConfigurationItemChangeNotification"
    }
  }

  depends_on = [aws_lambda_permission.allow_config]

  tags = {
    "Name" = "rualo"
  }
}
