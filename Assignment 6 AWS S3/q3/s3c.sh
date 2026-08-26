#!/bin/bash

BUCKET_NAME="my-static-website-bucket-$RANDOM"
REGION=$(aws configure get region)

# 1. Create the bucket
aws s3 mb s3://$BUCKET_NAME

# 2. Disable Block Public Access (Required for website hosting)
aws s3api put-public-access-block \
    --bucket $BUCKET_NAME \
    --public-access-block-configuration "BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=false,RestrictPublicBuckets=false"

# 3. Apply a public read bucket policy
cat <<EOF > website_policy.json
{
    "Version": "2012-10-17",
    "Statement": [{
        "Sid": "PublicReadGetObject",
        "Effect": "Allow",
        "Principal": "*",
        "Action": "s3:GetObject",
        "Resource": "arn:aws:s3:::$BUCKET_NAME/*"
    }]
}
EOF
aws s3api put-bucket-policy --bucket $BUCKET_NAME --policy file://website_policy.json

# 4. Enable website hosting
aws s3 website s3://$BUCKET_NAME/ --index-document index.html

# 5. Create and upload an index.html file
echo "<html><body><h1>Success! Static Website Hosted on S3.</h1></body></html>" > index.html
aws s3 cp index.html s3://$BUCKET_NAME/

# Display the URL
URL="http://$BUCKET_NAME.s3-website-$REGION.amazonaws.com"
echo "Website URL: $URL"
