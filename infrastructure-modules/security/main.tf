# --- The ID Badge (IAM Role) ---
# This role grants permission for a server (EC2) to say "I am allowed to use Systems Manager."

resource "aws_iam_role" "ssm_role" {
  name = "ec2_ssm_role"

  # This says: "Only entities that are EC2 instances can hold this badge."
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

# --- Adding Permissions to the Badge ---
# We attach a pre-made AWS policy that gives all the necessary rights for SSM.
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# --- The Profile (The physical card holder) ---
# EC2 instances can't hold a "Role" directly; they hold an "Instance Profile" which wraps the role.
resource "aws_iam_instance_profile" "ssm_profile" {
  name = "ec2_ssm_profile"
  role = aws_iam_role.ssm_role.name
}
