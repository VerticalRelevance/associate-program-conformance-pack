resource "aws_config_conformance_pack" "s3_compliance" {
  name = "s3-policy-conformance-pack-rualo"

  template_body = file("${path.module}/pack/conformance_pack.yaml")

  depends_on = [aws_lambda_permission.allow_config, aws_ssm_document.remediation, aws_iam_role_policy.remediation_policy]
}
