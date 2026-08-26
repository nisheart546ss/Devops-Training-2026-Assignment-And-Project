#!/bin/bash

# Configuration (Replace with your actual values)
AMI_ID="ami-0c55b159cbfafe1f0" # Example Amazon Linux 2 AMI
KEY_NAME="your-key-pair-name"
KEY_PATH="/path/to/your-key-pair.pem"
SG_ID="sg-xxxxxxxxxxxxxxxxx"

# 1. Create EC2 instance
echo "Creating EC2 Instance..."
INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --count 1 \
    --instance-type t2.micro \
    --key-name $KEY_NAME \
    --security-group-ids $SG_ID \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "Instance $INSTANCE_ID created. Waiting for it to run..."
aws ec2 wait instance-running --instance-ids $INSTANCE_ID

# 2. Display Public DNS
PUBLIC_DNS=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].PublicDnsName' \
    --output text)
echo "Public DNS of the EC2 Instance: $PUBLIC_DNS"

# 3. Write the remote script (to be executed on the EC2 instance)
cat << 'EOF' > remote_s3_script.sh
#!/bin/bash
NEW_BUCKET="my-ec2-attached-bucket-$RANDOM"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create a bucket
aws s3 mb s3://$NEW_BUCKET

# Attach an access point
aws s3control create-access-point \
    --account-id $ACCOUNT_ID \
    --name my-new-access-point \
    --bucket $NEW_BUCKET

echo "Successfully created bucket $NEW_BUCKET and attached an access point."
EOF

# 4. Wait for SSH port to open on the new instance
echo "Waiting 30 seconds for instance SSH to initialize..."
sleep 30

# 5. Copy the script to the EC2 instance (disabling strict host key checking for automation)
echo "Copying script to EC2..."
scp -i $KEY_PATH -o StrictHostKeyChecking=no remote_s3_script.sh ec2-user@$PUBLIC_DNS:~/.

# 6. SSH into the instance to execute the script
echo "Executing remote script via SSH..."
ssh -i $KEY_PATH -o StrictHostKeyChecking=no ec2-user@$PUBLIC_DNS "chmod +x remote_s3_script.sh && ./remote_s3_script.sh"
