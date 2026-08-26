#!/bin/bash

# Create the IAM user named 'Test'
aws iam create-user --user-name Test

# Attach Administrator access to the user
aws iam attach-user-policy \
    --user-name Test \
    --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

echo "Task 1 Complete: User 'Test' created with Administrator access."
