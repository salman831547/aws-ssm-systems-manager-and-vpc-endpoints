# infrastructure-modules/compute/main.tf

# --- The Bouncer (Security Group) ---
resource "aws_security_group" "ec2_sg" {
  name        = "${var.project_name}-ec2-sg"
  description = "Controls traffic for the server"
  vpc_id      = var.vpc_id

  # OUTBOUND Rule: "I allow this server to talk to ANYWHERE (0.0.0.0/0)."
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # -1 means All Protocols
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- Finding the Operating System (AMI) ---
# FIXED: Removed semicolons and used multiple lines
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# --- The Server Instance ---
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  iam_instance_profile   = var.iam_instance_profile
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y mysql
              EOF

  tags = { Name = "${var.project_name}-bastion" }
}
