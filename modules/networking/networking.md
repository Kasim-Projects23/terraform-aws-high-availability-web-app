# Networking Module – VPC

## Overview

This module provisions the AWS networking infrastructure for the highly available web application.

It creates a VPC across two Availability Zones, with separate public and private subnets, an Internet Gateway, route tables and a NAT Gateway.

The module is designed to separate internet-facing resources from the application infrastructure while providing reusable networking outputs for integration with other Terraform modules.

## Resources

| Resource | Purpose |
|---|---|
| `aws_vpc.main` | Creates the project VPC |
| `aws_subnet.main` | Creates public and private subnets across two Availability Zones |
| `aws_internet_gateway.main` | Provides internet connectivity for public subnets |
| `aws_route_table.public` | Defines routing for public subnets |
| `aws_route_table.private` | Defines routing for private subnets |
| `aws_route_table_association.public` | Associates public subnets with the public route table |
| `aws_route_table_association.private` | Associates private subnets with the private route table |
| `aws_eip.nat` | Allocates a public Elastic IP for the NAT Gateway |
| `aws_nat_gateway.main` | Provides outbound internet connectivity for private resources |

The module provisions 14 Terraform-managed AWS resources.

## Network Configuration

| Setting | Value |
|---|---|
| AWS Region | `eu-west-2` |
| VPC CIDR | `10.0.0.0/16` |
| Availability Zones | `eu-west-2a`, `eu-west-2b` |
| Public Subnets | 2 |
| Private Subnets | 2 |
| Internet Gateways | 1 |
| NAT Gateways | 1 |
| Route Tables | 2 |
| DNS Support | Enabled |
| DNS Hostnames | Enabled |

VPC and subnet CIDR ranges are supplied through Terraform variables.

### Subnet Configuration

The VPC is divided into four `/24` subnets.

| Subnet | CIDR Range | Availability Zone | Type |
|---|---|---|---|
| `public_1` | `10.0.1.0/24` | `eu-west-2a` | Public |
| `public_2` | `10.0.2.0/24` | `eu-west-2b` | Public |
| `private_1` | `10.0.3.0/24` | `eu-west-2a` | Private |
| `private_2` | `10.0.4.0/24` | `eu-west-2b` | Private |

The public subnets are intended to host internet-facing resources, such as the Application Load Balancer. The private subnets are intended for EC2 application instances, keeping the compute layer separate from direct internet access.

## VPC Configuration

The VPC is created using `var.vpc_cidr`, with DNS support and DNS hostnames enabled:

- `enable_dns_support = true`
- `enable_dns_hostnames = true`

These settings allow resources within the VPC to resolve DNS names and support DNS hostnames for instances.

Resources are tagged using the project name to simplify identification and management within AWS.

## Dynamic Subnet Creation

Subnets are created dynamically using Terraform `for_each` and a map of objects.

Each subnet configuration contains:

- `cidr_block`
- `availability_zone`
- `public`

The `each.key` value identifies the subnet, while `each.value` provides its configuration.

The `public` boolean is also used to filter subnets when creating route table associations and module outputs.

This approach avoids duplicating resource blocks and makes the module easier to maintain and extend.

## Public Subnets

The two public subnets are:

- `public_1` in `eu-west-2a`
- `public_2` in `eu-west-2b`

Both are configured with:

`map_public_ip_on_launch = true`

This allows instances launched into these subnets to receive public IPv4 addresses automatically, subject to their resource configuration.

The public route table provides a default route to the Internet Gateway, allowing appropriately configured resources to communicate with the internet.

The Application Load Balancer will use these subnets to receive incoming application traffic.

## Private Subnets

The two private subnets are:

- `private_1` in `eu-west-2a`
- `private_2` in `eu-west-2b`

Both are configured with:

`map_public_ip_on_launch = false`

These subnets are intended to host EC2 application instances without assigning them public IP addresses.

Their default route points to the NAT Gateway rather than directly to the Internet Gateway. This allows private instances to initiate outbound connections, such as downloading software updates or application dependencies.

The NAT Gateway does not provide unsolicited inbound internet access to private instances.

## Internet Gateway and Public Routing

An Internet Gateway is attached to the VPC to provide internet connectivity for resources in public subnets.

The public route table contains the following default route:

- Destination: `0.0.0.0/0`
- Target: Internet Gateway

Both public subnets are associated with this route table.

Route table associations are created dynamically using `for_each`, selecting only subnets where `public = true`.

## NAT Gateway and Private Routing

A NAT Gateway is deployed into the `public_1` subnet in `eu-west-2a`.

It uses an Elastic IP address to provide a public IPv4 address for outbound connections initiated by resources in the private subnets.

The Elastic IP is allocated using `aws_eip.nat`, with its allocation ID passed into the NAT Gateway resource.

An explicit dependency on the Internet Gateway is configured using `depends_on` to ensure the Internet Gateway is created before the NAT Gateway.

The private route table contains the following default route:

- Destination: `0.0.0.0/0`
- Target: NAT Gateway

Both private subnets are associated with this route table using dynamic `for_each` configuration, selecting subnets where `public = false`.

## Routing Overview

The routing configuration separates internet-facing resources from the private application infrastructure.

| Subnet Type | Default Route | Target |
|---|---|---|
| Public | `0.0.0.0/0` | Internet Gateway |
| Private | `0.0.0.0/0` | NAT Gateway |

AWS also creates a local route within the VPC, allowing communication between resources using the VPC's CIDR range.

The intended application traffic flow is:

1. Incoming internet traffic reaches the Application Load Balancer through the public subnets.
2. The load balancer forwards application traffic to EC2 instances in the private subnets.
3. Private instances initiate outbound internet connections through the NAT Gateway.

Security groups provide additional access controls between the load balancer and application instances.

## Terraform Module Inputs

The networking module accepts the following variables:

| Variable | Description |
|---|---|
| `project_name` | Used for resource naming and tagging |
| `vpc_cidr` | CIDR range for the VPC |
| `subnets` | Map containing subnet CIDRs, Availability Zones and public/private settings |
| `nat_subnet` | Identifies the public subnet used by the NAT Gateway |

The `subnets` variable uses a map of objects to manage subnet configuration centrally.

The `nat_subnet` variable is set to `public_1`, which is used to reference the corresponding subnet and retrieve its AWS subnet ID.

The root module passes these variables into the networking module.

## Terraform Module Outputs

The networking module exposes the following outputs:

| Output | Description |
|---|---|
| `vpc_id` | ID of the created VPC |
| `public_subnet_ids` | Map of public subnet names to their AWS subnet IDs |
| `private_subnet_ids` | Map of private subnet names to their AWS subnet IDs |

These outputs allow other modules to reference networking resources without hardcoding AWS resource IDs.

- **Security:** Uses `module.networking.vpc_id` when creating security groups.
- **Load Balancer:** Uses `module.networking.public_subnet_ids` to deploy the Application Load Balancer across both public subnets.
- **Compute:** Uses `module.networking.private_subnet_ids` to deploy EC2 instances into the private subnets.

## Deployment and Testing

The networking infrastructure was deployed and managed using Terraform.

The following commands were used:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

The Terraform plan showed 14 resources to add, with no changes or deletions.

After deployment, the AWS console was used to verify the VPC, subnets, route tables, Internet Gateway, NAT Gateway and route table associations.

Once testing and screenshot capture were complete, the infrastructure was destroyed:

```bash
terraform destroy
```

The NAT Gateway was confirmed deleted and the Elastic IP released.

## Screenshots

The following screenshots provide evidence of the deployed networking infrastructure.

### VPC Resource Map

![VPC Resource Map](../../docs/screenshots/01-vpc-resource-map.png)

VPC layout showing public and private subnets across both Availability Zones.

### VPC Configuration

![VPC Configuration](../../docs/screenshots/02-vpc-configuration.png)

VPC CIDR range and DNS configuration.

### Subnets Across Availability Zones

![Subnets Across Availability Zones](../../docs/screenshots/03-subnets-multi-az.png)

Four subnets and their Availability Zone placement.

### Public Route Table

![Public Route Table](../../docs/screenshots/04-public-route-table.png)

Public route table and its default route to the Internet Gateway.

### Private Route Table

![Private Route Table](../../docs/screenshots/05-private-route-table.png)

Private route table and its default route to the NAT Gateway.

### NAT Gateway

![NAT Gateway](../../docs/screenshots/06-nat-gateway.png)

NAT Gateway deployed in the public subnet.

### Terraform Deployment

![Terraform Apply](../../docs/screenshots/07-terraform-apply.png)

Terraform deployment output showing the infrastructure creation.

## Design Decisions

The networking architecture was designed to support an application distributed across two Availability Zones.

Public and private subnets were separated to keep the application compute layer isolated from direct internet access while allowing the load balancer to receive incoming traffic.

A map of objects and `for_each` were used to create subnets and route table associations dynamically, reducing duplicated configuration and improving maintainability.

A single NAT Gateway was selected to balance infrastructure costs against availability requirements. Deploying one Gateway rather than one per Availability Zone reduces ongoing costs, but introduces a dependency on `eu-west-2a` for outbound connectivity from both private subnets.

For a production environment requiring stronger availability, I would consider deploying a NAT Gateway in each Availability Zone, allowing each private subnet to use its local Gateway.

The networking module provides the foundation for the wider application architecture. Overall application availability will also depend on the load balancer, compute resources, Auto Scaling configuration and application health.

## Cost Considerations

The main networking costs to consider are:

- NAT Gateway hourly charges.
- NAT Gateway data processing charges.
- Public IPv4 address charges.
- Data transfer charges.

## Related Documentation

- [Load Balancer Module](../load-balancer/load-balancer.md)
- [Compute Module](../compute/compute.md)
- [Security Module](../security/security.md)
- [Project README](../../README.md)