# associate-program-conformance-pack

Detective Control:
look for S3 buckets that have public policy, where the policy grants permission to everyone rather than a specific role.

Reactive Control:
remediate after detecting non-compliance. look for policies where lambda response shows response["PolicyStatus"]["IsPublic"].
Solutions:
    a. delete policy entirely
    b. remove offending public permission statement(s)
    c. replace public principal with trusted principal


# Quickstart
## Launch test S3 buckets
1. `export AWS_PROFILE=<my-profile>`
2. `terraform init`
3. `terraform fmt -recursive`
4. `terraform validate`
5. `terraform plan`
6. `terraform apply`

`terraform destroy`

## Demo public bucket policy
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "TestPublicPolicy",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::rualo-test-bucket-03/config-test/*"
        }
    ]
}
```

## Check S3 public access
`python -c "from detect_s3_public_policy import check_public_policy; print(check_public_policy('rualo-test-bucket-01'))"`

# Useful Commands
Run Detection
- `aws configservice start-config-rules-evaluation --config-rule-names s3-public-policy-off`

- `aws configservice get-compliance-details-by-config-rule --config-rule-name s3-public-policy-off`

View remediation config
- `aws configservice describe-remediation-configurations --config-rule-names s3-public-policy-off`

View Remediation Execution status (was remediation run on the expected instance(s)?)
- `aws configservice describe-remediation-execution-status --config-rule-name s3-public-policy-off`

# Resources
- https://stackoverflow.com/questions/76816089/how-to-add-public-access-s3-policy-on-terraform
- https://www.geeksforgeeks.org/devops/integrating-aws-lambda-with-terraform/
- https://docs.aws.amazon.com/systems-manager-automation-runbooks/latest/userguide/automation-aws-remove-s3-wildcard.html
- https://us-east-1.console.aws.amazon.com/systems-manager/documents/AWSConfigRemediation-RemovePrincipalStarFromS3BucketPolicy/content?region=us-east-1#