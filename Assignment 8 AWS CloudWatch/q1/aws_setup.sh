#!/bin/bash

# ==========================================
# Variables - Update these before running!
# ==========================================
AMI_ID="ami-0332d564d76dbd8d6"         # Replace with a valid AMI ID for your region (e.g., Amazon Linux 2023)
INSTANCE_TYPE="t2.micro"               # Free-tier eligible instance type
KEY_NAME="cloudkkey"          # Replace with your actual AWS Key Pair name
EMAIL="nishita1357sahoo@gmail.com"         # Replace with your email for SNS notifications

# ==========================================
# Step 1: Create SNS Topic & Subscription
# ==========================================
echo "Creating SNS Topic..."
TOPIC_ARN=$(aws sns create-topic \
    --name EC2-High-CPU-Alerts \
    --query 'TopicArn' \
    --output text)

echo "SNS Topic created with ARN: $TOPIC_ARN"

echo "Subscribing $EMAIL to the SNS Topic..."
aws sns subscribe \
    --topic-arn "$TOPIC_ARN" \
    --protocol email \
    --notification-endpoint "$EMAIL" > /dev/null

echo "IMPORTANT: Please check your email inbox for '$EMAIL' to confirm the SNS subscription."
echo "------------------------------------------"

# ==========================================
# Step 2: Create EC2 Instance
# ==========================================
echo "Launching EC2 instance..."
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --count 1 \
    --instance-type "$INSTANCE_TYPE" \
    --key-name "$KEY_NAME" \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "EC2 Instance launched with ID: $INSTANCE_ID"

echo "Waiting for the instance to enter the 'running' state..."
aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
echo "Instance $INSTANCE_ID is now running."
echo "------------------------------------------"

# ==========================================
# Step 3: Create CloudWatch Metric & Alarm
# ==========================================
echo "Creating CloudWatch Alarm for CPU Utilization..."

# This creates an alarm that triggers if CPU Utilization goes above 80% for one 5-minute period.
aws cloudwatch put-metric-alarm \
    --alarm-name "High-CPU-Alarm-$INSTANCE_ID" \
    --alarm-description "Triggers when CPU exceeds 80% for 5 minutes" \
    --metric-name CPUUtilization \
    --namespace AWS/EC2 \
    --statistic Average \
    --period 300 \
    --threshold 80 \
    --comparison-operator GreaterThanThreshold \
    --dimensions "Name=InstanceId,Value=$INSTANCE_ID" \
    --evaluation-periods 1 \
    --alarm-actions "$TOPIC_ARN"

echo "CloudWatch Alarm successfully created and linked to the SNS Topic!"
echo "Assignment complete."
