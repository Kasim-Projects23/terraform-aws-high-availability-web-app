variable "project_name" {
  description = "Name used to identify project resources"
  type        = string
}



variable "vpc_cidr" {
  description = "CIDR range for the VPC"
  type        = string
}



variable "subnets" {
  description = "Configuration for subnets"
  type = map(object({
    cidr_block        = string
    availability_zone = string
    public            = bool
  }))
}



variable "nat_subnet" {
  description = "Public subnet key used for the NAT Gateway"
  type        = string
}