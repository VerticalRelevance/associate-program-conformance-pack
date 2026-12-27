provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_role" {

  name = "config-detective-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

}

resource "aws_iam_role_policy" "lambda_policy" {
  name = "get-bucket-policy-rualo"
  role = aws_iam_role.lambda_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetBucketPolicyStatus",
        ]
        Effect   = "Allow"
        Resource = "arn:aws:s3:::*"
      },
      {
        Action   = "config:PutEvaluations"
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {

  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"

}

data "archive_file" "detect_s3_public_access" {
  type        = "zip"
  source_file = "detect_s3_public_access.py"
  output_path = "detect_s3_public_access.zip"
}

resource "aws_lambda_function" "lambda" {
  function_name    = "rualo_check_s3_public_policy"
  filename         = data.archive_file.detect_s3_public_access.output_path
  source_code_hash = data.archive_file.detect_s3_public_access.output_base64sha256
  role             = aws_iam_role.lambda_role.arn
  handler          = "detect_s3_public_access.lambda_handler"
  runtime          = "python3.14"

}

resource "aws_lambda_permission" "allow_config" {
  statement_id  = "AllowExecutionFromConfig"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda.function_name
  principal     = "config.amazonaws.com" # the service receiving permission
}
