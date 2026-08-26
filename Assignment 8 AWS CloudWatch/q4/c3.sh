#!/bin/bash
set -e # Stops the script immediately if any command fails

# REPLACE THESE WITH YOUR ACTUAL IDs
AMI_ID="ami-06e78a71af43ef21a" 
SUBNET_ID="subnet-0650b1f84f86fe465"
# This MUST be the ID starting with sg-, NOT the group name
SG_ID="sg-03ccf5dc6a1a2a584" 
KEY_NAME="cloudkey"

DASHBOARD_NAME="EC2-Network-Dashboard"
REGION="us-east-1" # Make sure this matches your AWS region

echo "Creating EC2 instance..."
# Create EC2 Instance and grab the Instance ID
NEW_INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --count 1 \
    --instance-type t3.micro \
    --key-name "$KEY_NAME" \
    --security-group-ids "$SG_ID" \
    --subnet-id "$SUBNET_ID" \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "Successfully created EC2 Instance: $NEW_INSTANCE_ID"

echo "Updating CloudWatch Dashboard..."
# Create the JSON widget payload using a Heredoc for clean formatting
NEW_WIDGET=$(cat <<EOF
{
  "widgets": [
    {
      "type": "metric",
      "x": 0,
      "y": 0,
      "width": 12,
      "height": 6,
      "properties": {
        "metrics": [
          [ "AWS/EC2", "NetworkIn", "InstanceId", "$NEW_INSTANCE_ID" ],
          [ "AWS/EC2", "NetworkOut", "InstanceId", "$NEW_INSTANCE_ID" ]
        ],
        "view": "timeSeries",
        "stacked": false,
        "region": "$REGION",
        "title": "$NEW_INSTANCE_ID Network Metrics"
      }
    }
  ]
}
EOF
)

# Update CloudWatch Dashboard with new instance metrics
aws cloudwatch put-dashboard --dashboard-name "$DASHBOARD_NAME" --dashboard-body "$NEW_WIDGET"

echo "Dashboard successfully updated!"
