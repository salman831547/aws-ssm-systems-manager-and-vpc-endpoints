# This file defines the "Input Dials" for our project.

variable "aws_region" {
  description = "The physical location where we build our servers (e.g., US East)."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "A label we stick on every resource so we know it belongs to us."
  type        = string
  default     = "student-project"
}

variable "db_password" {
  description = "The secret password for the database. In real life, never write this here!"
  type        = string
  sensitive   = true # This hides the password from being printed in logs
  default     = "SecurePass123!"
}
