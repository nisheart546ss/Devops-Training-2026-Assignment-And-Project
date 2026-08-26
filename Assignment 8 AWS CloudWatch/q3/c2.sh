
#!/bin/bash
EMAIL="nishita1357sahoo@gmail.com"
INSTANCE_ID="i-xxxxxxxxxxxxxxxxx"
TOPIC_NAME="Network-Alerts"
DASHBOARD_NAME="EC2-Network-Dashboard"

# Create SNS Topic and Subscribe
TOPIC_ARN=$(aws sns create-topic --name "$TOPIC_NAME" --query 'TopicArn' --output text)
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol email --notification-endpoint "$EMAIL"

# Create CloudWatch Alarm for NetworkIn
aws cloudwatch put-metric-alarm \
    --alarm-name "High-NetworkIn-Alarm" \
    --metric-name NetworkIn --namespace AWS/EC2 \
    --statistic Average --period 300 --threshold 50000000 \
    --comparison-operator GreaterThanThreshold --evaluation-periods 1 \
    --alarm-actions "$TOPIC_ARN" \
    --dimensions Name=InstanceId,Value="$INSTANCE_ID"

# Create CloudWatch Dashboard (NetworkIn & NetworkOut)
DASHBOARD_BODY='{"widgets":[{"type":"metric","x":0,"y":0,"width":12,"height":6,"properties":{"metrics":[["AWS/EC2","NetworkIn","InstanceId","'$INSTANCE_ID'"],["AWS/EC2","NetworkOut","InstanceId","'$INSTANCE_ID'"]],"view":"timeSeries","stacked":false,"region":"us-east-1","title":"Network Traffic"}}]}'

aws cloudwatch put-dashboard --dashboard-name "$DASHBOARD_NAME" --dashboard-body "$DASHBOARD_BODY"
