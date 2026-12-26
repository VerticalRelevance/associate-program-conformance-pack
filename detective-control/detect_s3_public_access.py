import json
import boto3
from botocore.exceptions import ClientError
from datetime import datetime

s3 = boto3.client("s3")
config = boto3.client("config")


def check_public_policy(bucket_name: str) -> str:
    """
    # public policy == "Principal" : "*"
    # private policy == "Principal" : {"AWS": arn:aws:iam...:role/myRole"}

    """
    try:
        response = s3.get_bucket_policy_status(Bucket=bucket_name)

        if response["PolicyStatus"]["IsPublic"]:
            return "NON_COMPLIANT"

        return "COMPLIANT"
    except ClientError as error:
        code = error.response["Error"]["Code"]

        if code == "NoSuchBucketPolicy":
            print("NoSuchBucketPolicy error raised!")
            return "COMPLIANT"

        if code == "NoSuchBucket":
            return "NOT_APPLICABLE"

        raise


def lambda_handler(event, context):
    invoking_event = json.loads(event["invokingEvent"])

    configuration_item = invoking_event["configurationItem"]

    bucket_name = configuration_item["resourceId"]
    resource_type = configuration_item["resourceType"]

    compliance = check_public_policy(bucket_name=bucket_name)

    print(f"{bucket_name}: {compliance}")

    # evaluate
    evaluation = {
        "ComplianceResourceType": resource_type,
        "ComplianceResourceId": bucket_name,
        "ComplianceType": compliance,
        "OrderingTimestamp": datetime.fromisoformat(
            configuration_item["configurationItemCaptureTime"]
        ),
    }

    return config.put_evaluations(
        Evaluations=[evaluation], ResultToken=event["resultToken"]
    )
