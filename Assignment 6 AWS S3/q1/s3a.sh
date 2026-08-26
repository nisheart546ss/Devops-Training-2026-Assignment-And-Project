#!/bin/bash

# Define a unique prefix to locate the bucket later
PREFIX="my-random-assignment-bucket"

# 1. Create the bucket with a random number (suppress output)
aws s3 mb s3://$PREFIX-$RANDOM > /dev/null 2>&1

# 2. Retrieve the bucket name using AWS CLI query
BUCKET_NAME=$(aws s3api list-buckets \
    --query "Buckets[?starts_with(Name, \`$PREFIX\`)].Name" \
    --output text)
echo "Retrieved Bucket Name: $BUCKET_NAME"

# 3. Create a dummy script and copy it to the bucket
echo "echo 'Hello from S3'" > my_script.sh
aws s3 cp my_script.sh s3://$BUCKET_NAME/

# 4. Display the contents of the bucket
echo "Contents of $BUCKET_NAME:"
aws s3 ls s3://$BUCKET_NAME/

# 5. Delete the file and then the bucket
aws s3 rm s3://$BUCKET_NAME/my_script.sh
aws s3 rb s3://$BUCKET_NAME/
echo "Bucket deleted successfully."
