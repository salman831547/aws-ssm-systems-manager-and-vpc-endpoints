# --- The Database Bouncer (Security Group) ---
resource "aws_security_group" "db_sg" {
  name        = "${var.project_name}-rds-sg"
  description = "Only allows traffic from the specific EC2 server"
  vpc_id      = var.vpc_id

  # INBOUND Rule: "I only open port 3306 (MySQL) if the visitor is wearing the EC2 Bouncer's Badge."
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.source_sg_id] # This is the Zero Trust magic!
  }
}

# --- Grouping the Rooms ---
# RDS needs to know which subnets it is allowed to use.
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-subnet-group"
  subnet_ids = var.subnet_ids
}

# --- The Database Engine ---
resource "aws_db_instance" "mysql" {
  identifier             = "${var.project_name}-db"
  allocated_storage      = 20    # 20 GB of space
  storage_type           = "gp2" # General Purpose SSD
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro" # Size: Small
  db_name                = "appdb"       # Name of the database inside MySQL
  username               = "admin"
  password               = var.db_password
  parameter_group_name   = "default.mysql8.0"
  skip_final_snapshot    = true # Don't take a backup when deleting (for learning only)
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
}
