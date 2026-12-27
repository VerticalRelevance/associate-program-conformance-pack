# associate-program-conformance-pack

# Quickstart
## Launch test S3 buckets
1. `export AWS_PROFILE=<my-profile>`
2. `terraform init`
3. `terraform fmt -recursive`
4. `terraform validate`
5. `terraform plan`
6. `terraform apply`

`terraform destroy`

## Check S3 public access
`python -c "from detect_s3_public_access import check_public_access; print(check_public_access('rualo-test-bucket-01'))"`

# Useful Commands
- `aws configservice start-config-rules-evaluation --config-rule-names s3-public-policy-off`

- `aws configservice get-compliance-details-by-config-rule --config-rule-name s3-public-policy-off`

# Resources
- https://stackoverflow.com/questions/76816089/how-to-add-public-access-s3-policy-on-terraform
- https://www.geeksforgeeks.org/devops/integrating-aws-lambda-with-terraform/