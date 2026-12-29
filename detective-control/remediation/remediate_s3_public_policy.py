import json
import boto3
from botocore.exceptions import ClientError

s3 = boto3.client("s3")


def remove_principal_star_from_policy(statements) -> list[str]:
    # remove public policy statement
    # NOTE: assumes its an Allow * policy
    remaining = [
        statement
        for statement in statements
        if not (
            statement.get("Effect") == "Allow" and statement.get("Principal") == "*"
        )
    ]

    return remaining


def remediate_public_policy(bucket_name: str) -> str:
    """
    # public policy == "Principal" : "*"
    # private policy == "Principal" : {"AWS": arn:aws:iam...:role/myRole"}

    """
    try:
        response = s3.get_bucket_policy_status(Bucket=bucket_name)

        if not response["PolicyStatus"]["IsPublic"]:
            return "Bucket is already compliant"

        response = s3.get_bucket_policy(Bucket=bucket_name)
        policy = json.loads(response["Policy"])

    except ClientError as error:
        code = error.response["Error"]["Code"]

        if code in ("NoSuchBucketPolicy", "NoSuchBucket"):
            return "Can't remediate"
        raise

    statements = policy["Statement"]

    if isinstance(statements, dict):
        statements = [statements]

    revised_policy = remove_principal_star_from_policy(statements)

    # replace with new policy
    if revised_policy:
        policy["Statement"] = revised_policy

        s3.put_bucket_policy(Bucket=bucket_name, Policy=json.dumps(policy))

    # or delete the policy
    else:
        s3.delete_bucket_policy(Bucket=bucket_name)

    return "Public policy statement removed"


def lambda_handler(event, context):
    bucket_name = event["BucketName"]

    result = remediate_public_policy(bucket_name)
    print(f"{bucket_name}: {result}")

    return {"BucketName": bucket_name, "Result": result}
