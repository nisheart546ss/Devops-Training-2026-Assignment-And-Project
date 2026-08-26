# Create VPC and capture VpcId
VpcId=$(aws ec2 create-vpc --cidr-block 10.0.0.0/16 --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=SecureVPC}]' --query 'Vpc.VpcId' --output text)
echo "VPC_ID=$VpcId" >> vars.env

# Verify creation
aws ec2 describe-vpcs --vpc-ids $VpcId --query 'Vpcs[*].[VpcId, State, CidrBlock]' --output table
