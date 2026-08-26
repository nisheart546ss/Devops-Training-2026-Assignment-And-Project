#!/bin/bash

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create missing users
aws iam create-user --user-name Test1
aws iam create-user --user-name Test2

# Create the user group
aws iam create-group --group-name testing

# Add users to the group
aws iam add-user-to-group --user-name Test1 --group-name testing
aws iam add-user-to-group --user-name Test2 --group-name testing

# Create an inline policy allowing the group to assume the Tester-role
cat <<EOF > assume-role-policy.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "sts:AssumeRole",
      "Resource": "arn:aws:iam::${ACCOUNT_ID}:role/Tester-role"
    }
  ]
}
EOF

# Attach the permission to the group
aws iam put-group-policy \
    --group-name testing \
    --policy-name AssumeTesterRolePolicy \
    --policy-document file://assume-role-policy.json

echo "Task 3 Complete: Group 'testing' created, users added, and role access granted."S
