# ==============================================================================
# 0. Data Sources
# This automatically fetches the available Availability Zones (AZs) in our region
# so we don't have to hardcode "us-east-1a" and "us-east-1b".
# ==============================================================================
data "aws_availability_zones" "available" {
  state = "available"
}

# ==============================================================================
# 1. The Virtual Private Cloud (VPC)
# Think of the VPC as a completely isolated, private virtual building in AWS.
# The CIDR block (10.0.0.0/16) defines the range of IP addresses for this building.
# It gives us 65,536 private IP addresses to use.
# ==============================================================================
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  
  # enable_dns_support and enable_dns_hostnames are important!
  # They allow the EC2 instances inside this VPC to get public DNS names 
  # (e.g., ec2-1-2-3-4.compute-1.amazonaws.com)
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "devops-assignment-vpc"
  }
}

# ==============================================================================
# 2. The Internet Gateway (IGW)
# This is the "front door" of your virtual building. 
# Without it, nobody inside the VPC can reach the outside internet, 
# and nobody on the internet can reach inside (like reaching your web app).
# ==============================================================================
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id # We attach the front door to our specific building (VPC)

  tags = {
    Name = "devops-assignment-igw"
  }
}

# ==============================================================================
# 3. Public Subnets
# Subnets are like "rooms" inside your VPC building. 
# We need at least TWO subnets in different Availability Zones (AZs) 
# because Application Load Balancers (ALBs) require a minimum of two AZs for high availability.
# We set map_public_ip_on_launch = true so any EC2 instance put here gets a public IP.
# ==============================================================================
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24" # 256 IPs for this room
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true          # Crucial for instances to be reachable from the internet

  tags = {
    Name = "devops-public-subnet-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "devops-public-subnet-2"
  }
}

# ==============================================================================
# 4. Route Table
# This is the "map" or "directory" for the subnets. 
# We are adding a rule that says: "If traffic is trying to go ANYWHERE on the internet (0.0.0.0/0), 
# send it through the Internet Gateway (the front door)."
# ==============================================================================
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "devops-public-rt"
  }
}

# ==============================================================================
# 5. Route Table Associations
# Finally, we have to hand the "map" (Route Table) to the people in the "rooms" (Subnets).
# If we don't explicitly associate them, the subnets won't know how to reach the internet.
# ==============================================================================
resource "aws_route_table_association" "public_1_assoc" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_2_assoc" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_rt.id
}
