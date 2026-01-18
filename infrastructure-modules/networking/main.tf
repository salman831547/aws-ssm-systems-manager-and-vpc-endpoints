# --- 1. The House (VPC) ---
# A VPC is your own private network in the cloud. No one else can enter unless we let them.
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16" # The address range for the whole house
  enable_dns_hostnames = true          # Gives resources human-readable names
  tags                 = { Name = "${var.project_name}-vpc" }
}

# --- 2. The Front Door (Internet Gateway) ---
# Allows traffic to enter/exit the house to the public internet.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

# --- 3. The Rooms (Subnets) ---

# Public Room: Has direct access to the Front Door (Internet).
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true # Automatically gives a Public IP
  tags                    = { Name = "${var.project_name}-public" }
}

# Private Room 1: Deep inside the house. No direct path to the Front Door.
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.region}a"
  tags              = { Name = "${var.project_name}-private-1" }
}

# Private Room 2: In a different physical building (Availability Zone B) for safety.
resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "${var.region}b"
  tags              = { Name = "${var.project_name}-private-2" }
}

# --- 4. The One-Way Window (NAT Gateway) ---
# Allows servers in Private Rooms to "look out" (download updates) but prevents the internet from looking in.
resource "aws_eip" "nat" { domain = "vpc" } # A static IP address for the NAT

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id       # Must live in the Public Room to see the Front Door
  depends_on    = [aws_internet_gateway.igw] # Can't work without the Front Door
}

# --- 5. The Hallway Signs (Route Tables) ---

# Public Route: Says "To go to the internet, go through the Front Door (IGW)."
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0" # 0.0.0.0/0 means "Anywhere in the world"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Private Route: Says "To go to the internet, go through the One-Way Window (NAT)."
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
}

# Connecting the Rooms to the Signs
resource "aws_route_table_association" "pub" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "priv1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "priv2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}
