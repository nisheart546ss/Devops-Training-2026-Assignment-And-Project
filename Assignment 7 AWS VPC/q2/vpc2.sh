# Get the first available AZ in your region
AZ=$(aws ec2 describe-availability-zones --query 'AvailabilityZones[0].ZoneName' --output text)

# Create Public Subnet
PublicSubnetId=$(aws ec2 create-subnet --vpc-id $VpcId --cidr-block 10.0.1.0/24 --availability-zone $AZ --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=PublicSubnet}]' --query 'Subnet.SubnetId' --output text)
echo "PUBLIC_SUBNET_ID=$PublicSubnetId" >> vars.env

# Create Private Subnet
PrivateSubnetId=$(aws ec2 create-subnet --vpc-id $VpcId --cidr-block 10.0.2.0/24 --availability-zone $AZ --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=PrivateSubnet}]' --query 'Subnet.SubnetId' --output text)
echo "PRIVATE_SUBNET_ID=$PrivateSubnetId" >> vars.env
