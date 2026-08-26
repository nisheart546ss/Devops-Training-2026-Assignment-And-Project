#!/bin/bash
set -e # Stops the script if any command fails

# REPLACE THESE WITH YOUR ACTUAL IDs
VPC_ID="vpc-067087f68e4e681ad" 
LOG_GROUP_NAME="VPC-Flow-Logs-Group"
ROLE_ARN="arn:aws:iam::176972295087:role/FlowLogsRole" 
# Check if Log Group exists; if not, create it
if aws logs describe-log-groups --log-group-name-prefix "$LOG_GROUP_NAME" --query 'logGroups[*].logGroupName' --output text | grep -q "^$LOG_GROUP_NAME$"; then
    echo "Log Group '$LOG_GROUP_NAME' already exists. Skipping creation."
else
    aws logs create-log-group --log-group-name "$LOG_GROUP_NAME"
    echo "Created Log Group: $LOG_GROUP_NAME"
fi

# Create VPC Flow Log
aws ec2 create-flow-logs \
    --resource-type VPC \
    --resource-ids "$VPC_ID" \
    --traffic-type ALL \
    --log-group-name "$LOG_GROUP_NAME" \
    --deliver-logs-permission-arn "$ROLE_ARN"

echo "Flow Log successfully created for VPC: $VPC_ID"
