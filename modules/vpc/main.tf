locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }

  public_subnets = {
    for idx, cidr in var.public_subnet_cidrs : var.availability_zones[idx] => cidr
  }

  private_subnets = {
    for idx, cidr in var.private_subnet_cidrs : var.availability_zones[idx] => cidr
  }

  az_prefix_pattern = "/^[a-z]+-[a-z]+-/"
}

resource "aws_vpc" "ecomerce-dev-vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, { Name = "${var.project_name}-vpc" })

  lifecycle {
    precondition {
      condition = (
        length(var.public_subnet_cidrs) == length(var.availability_zones) &&
        length(var.private_subnet_cidrs) == length(var.availability_zones)
      )
      error_message = "Number of public and private subnet CIDRs must equal the number of availability zones."
    }
  }
}

resource "aws_internet_gateway" "ecomerce-dev-igw" {
  vpc_id = aws_vpc.ecomerce-dev-vpc.id

  tags = merge(local.common_tags, { Name = "${var.project_name}-igw" })
}

resource "aws_subnet" "ecomerce-dev-public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.ecomerce-dev-vpc.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-${replace(each.key, local.az_prefix_pattern, "")}"
  })
}

resource "aws_subnet" "ecomerce-dev-private" {
  for_each = local.private_subnets

  vpc_id            = aws_vpc.ecomerce-dev-vpc.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-${replace(each.key, local.az_prefix_pattern, "")}"
  })
}

resource "aws_route_table" "ecomerce-dev-rt-public" {
  vpc_id = aws_vpc.ecomerce-dev-vpc.id

  tags = merge(local.common_tags, { Name = "${var.project_name}-rt-public" })
}

# No NAT gateway (cost): private subnets have no internet route
resource "aws_route_table" "ecomerce-dev-rt-private" {
  vpc_id = aws_vpc.ecomerce-dev-vpc.id

  tags = merge(local.common_tags, { Name = "${var.project_name}-rt-private" })
}

resource "aws_route" "ecomerce-dev-public-internet" {
  route_table_id         = aws_route_table.ecomerce-dev-rt-public.id
  destination_cidr_block = var.internet_cidr
  gateway_id             = aws_internet_gateway.ecomerce-dev-igw.id
}

resource "aws_route_table_association" "ecomerce-dev-public" {
  for_each = aws_subnet.ecomerce-dev-public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.ecomerce-dev-rt-public.id
}

resource "aws_route_table_association" "ecomerce-dev-private" {
  for_each = aws_subnet.ecomerce-dev-private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.ecomerce-dev-rt-private.id
}