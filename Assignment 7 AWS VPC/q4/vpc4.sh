# Create route table
RouteTableId=$(aws ec2 create-route-table --vpc-id $VpcId --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=PublicRouteTable}]' --query 'RouteTable.RouteTableId' --output text)

# Add route to IGW
aws ec2 create-route --route-table-id $RouteTableId --destination-cidr-block 0.0.0.0/0 --gateway-id $IgwId

# Associate with public subnet
aws ec2 associate-route-table --subnet-id $PublicSubnetId --route-table-id $RouteTableId

# Verify association and print destination CIDR
aws ec2 describe-route-tables --route-table-ids $RouteTableId --query 'RouteTables[*].Routes[*].[DestinationCidrBlock, GatewayId]' --output table
