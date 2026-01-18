# infrastructure-modules/database/variables.tf

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "subnet_ids" {
  description = "A list of private subnet IDs for the DB subnets"
  type        = list(string)
}

variable "source_sg_id" {
  description = "The Security Group ID of the EC2 instance (The Bouncer)"
  type        = string
}

variable "db_password" {
  description = "The password for the database"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "The project name tag"
  type        = string
}
