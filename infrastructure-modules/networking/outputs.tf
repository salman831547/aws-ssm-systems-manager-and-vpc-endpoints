output "vpc_id" {
  value = aws_vpc.main.id
}

output "private_subnet_ids" {
  # We return a list of both private subnet IDs
  value = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}
