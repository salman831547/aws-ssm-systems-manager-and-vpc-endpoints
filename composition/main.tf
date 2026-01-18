# This is the Master Plan. It ties all the blueprints together.

# This tells Terraform: "We need the official AWS tools, version 5.0 or newer."
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0.0"
}

provider "aws" {
  region = var.aws_region # Tells Terraform which AWS region to talk to
}

# --- Team 1: Networking ---
# Builds the virtual datacenter (VPC), rooms (Subnets), and doors (Gateways).
module "networking" {
  source       = "../infrastructure-modules/networking"
  region       = var.aws_region
  project_name = var.project_name
}

# --- Team 2: Security ---
# Creates the "ID Badge" (IAM Role) that lets our server talk to AWS Systems Manager.
module "security" {
  source = "../infrastructure-modules/security"
}

# --- Team 3: Compute ---
# Builds the server (EC2) inside the private room built by Team 1.
module "compute" {
  source               = "../infrastructure-modules/compute"
  vpc_id               = module.networking.vpc_id                # Needs the VPC ID from Team 1
  subnet_id            = module.networking.private_subnet_ids[0] # Puts server in the first private room
  iam_instance_profile = module.security.instance_profile_name   # Gives the server the ID Badge from Team 2
  project_name         = var.project_name
}

# --- Team 4: Database ---
# Builds the database inside the private rooms and locks it down.
module "database" {
  source     = "../infrastructure-modules/database"
  vpc_id     = module.networking.vpc_id
  subnet_ids = module.networking.private_subnet_ids # Database uses multiple private rooms for safety

  # SECURITY LINK: Only allow traffic from the Compute Server's Security Group (The Bouncer)
  source_sg_id = module.compute.security_group_id

  db_password  = var.db_password
  project_name = var.project_name
}
