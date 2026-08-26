# Allocate Elastic IP
EipAllocationId=$(aws ec2 allocate-address --domain vpc --query 'AllocationId' --output text)

# Create NAT Gateway in Public Subnet
NatGwId=$(aws ec2 create-nat-gateway --subnet-id $PublicSubnetId --allocation-id $EipAllocationId --query 'NatGateway.NatGatewayId' --output text)

# Wait for NAT Gateway to become available before creating the route
aws ec2 wait nat-gateway-available --nat-gateway-ids $NatGwId

# Create Private Route Table
PrivateRouteTableId=$(aws ec2 create-route-table --vpc-id $VpcId --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=PrivateRouteTable}]' --query 'RouteTable.RouteTableId' --output text)

# Add route to NAT Gateway
aws ec2 create-route --route-table-id $PrivateRouteTableId --destination-cidr-block 0.0.0.0/0 --nat-gateway-id $NatGwId

# Associate with Private Subnet
aws ec2 associate-route-table --subnet-id $PrivateSubnetId --route-table-id $PrivateRouteTableId
