
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}



output "public_subnet_ids" {
  description = "Map of public subnet names to their IDs"
  value = {
    for key, subnet in aws_subnet.main :
    key => subnet.id
    if var.subnets[key].public
  }
}



output "private_subnet_ids" {
  description = "Map of private subnet names to their IDs"
  value = {
    for key, subnet in aws_subnet.main :
    key => subnet.id
    if !var.subnets[key].public
  }
}