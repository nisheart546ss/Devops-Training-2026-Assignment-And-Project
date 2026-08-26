# 1. Create VPC
resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
}

# 2. Create Subnet
resource "aws_subnet" "main_subnet" {
  vpc_id     = aws_vpc.main_vpc.id
  cidr_block = "10.0.1.0/24"
}

# 3. Create Internet Gateway (Required for 0.0.0.0/0 route)
resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.main_vpc.id
}

# 4. Create Route Table with 0.0.0.0/0 route
resource "aws_route_table" "main_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main_igw.id
  }
}

# 5. Attach Route Table to Subnet
resource "aws_route_table_association" "main_rta" {
  subnet_id      = aws_subnet.main_subnet.id
  route_table_id = aws_route_table.main_rt.id
}

# 6. Create EC2 Instance in the Subnet
resource "aws_instance" "web_instance" {
  ami           = "ami-0355fe804a20b1627" # Replace with valid AMI ID
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.main_subnet.id
}
