# Launch private instance (no public IP)
aws ec2 run-instances \
    --image-id $AMI_ID \
    --count 1 \
    --instance-type t2.micro \
    --key-name $KEY_NAME \
    --security-group-ids $PRIVATE_SG_ID \
    --subnet-id $PrivateSubnetId \
    --no-associate-public-ip-address \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=PrivateApp}]'

# To test (from your local machine):
# 1. SSH into PublicNginx: ssh -i key.pem ec2-user@<Public-IP>
# 2. From PublicNginx, SSH to PrivateApp: ssh -i key.pem ec2-user@<Private-IP>
# 3. Inside PrivateApp, test internet: curl -I https://google.com
