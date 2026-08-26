#!/bin/bash

# Fetch your AWS Account ID dynamically
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# 2a. Create a Trust Policy document (Allows entities in your account to assume the role)
cat <<EOF > trust-policy.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::${ACCOUNT_ID}:root" },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

# Create the Tester-role
aws iam create-role --role-name Tester-role --assume-role-policy-document file://trust-policy.json

# 2b. Create the custom S3 Read-Only Access policy document
cat <<EOF > s3-readonly-policy.json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:Get*",
                "s3:List*"
            ],
            "Resource": "*"
        }
    ]
}
EOF

# Create the Tester-Policy
aws iam create-policy --policy-name Tester-Policy --policy-document file://s3-readonly-policy.json

# 2c. Attach the policy to the role
aws iam attach-role-policy \
    --role-name Tester-role \
    --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/Tester-Policy

echo "Task 2 Complete: Role 'Tester-role' and policy 'Tester-Policy' created and attached."
