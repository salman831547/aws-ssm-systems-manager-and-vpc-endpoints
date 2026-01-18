# infrastructure-modules/compute/variables.tf

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "The ID of the specific subnet for the EC2"
  type        = string
}

variable "iam_instance_profile" {
  description = "The IAM Instance Profile name (The ID Badge)"
  type        = string
}

variable "project_name" {
  description = "The project name tag"
  type        = string
}
