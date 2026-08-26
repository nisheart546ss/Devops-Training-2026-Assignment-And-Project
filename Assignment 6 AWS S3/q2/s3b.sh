#!/bin/bash

# Replace with your actual existing bucket name
BUCKET_NAME="bucks3b"

# Create a sample JSON policy (Public Read Access)
cat <<EOF > bucket_policy.json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::$BUCKET_NAME/*"
        }
    ]
}
EOF

# Apply the policy to the bucket
aws s3api put-bucket-policy --bucket $BUCKET_NAME --policy file://bucket_policy.json
echo "Access control policy successfully modified for $BUCKET_NAME."
