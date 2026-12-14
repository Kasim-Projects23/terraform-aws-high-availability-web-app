# AWS Highly Available Web Application

## Overview

A Terraform-based AWS infrastructure project designed to deploy a highly available, scalable and secure web application.

The project uses a modular Infrastructure as Code approach to provision and manage AWS resources, with a focus on network architecture, security, scalability and application availability.

Infrastructure is being developed and deployed incrementally, with individual components configured, validated and tested before integration.

## Architecture

The target architecture spans two AWS Availability Zones and includes:

- **Amazon VPC:** Isolated network environment with public and private subnets.
- **Internet Gateway:** Provides internet connectivity for public-facing resources.
- **NAT Gateway:** Enables outbound internet connectivity from private subnets.
- **Application Load Balancer:** Distributes incoming application traffic.
- **Amazon EC2:** Hosts the application within private subnets.
- **Auto Scaling Group:** Maintains application capacity across multiple Availability Zones.
- **Security Groups:** Controls traffic between infrastructure components.

## Technology Stack

- AWS
- Terraform
- Amazon VPC
- Amazon EC2
- Application Load Balancer
- Auto Scaling
- Git and GitHub

## Implementation Progress

### Completed – Networking Module

- Provisioned a VPC across two Availability Zones.
- Configured two public and two private subnets.
- Implemented Internet Gateway and public/private route tables.
- Deployed a NAT Gateway with an Elastic IP.
- Used Terraform variables, outputs and `for_each` for dynamic resource creation.
- Validated and deployed the infrastructure, verified the configuration and destroyed resources after testing.

See [Networking Module Documentation](modules/networking/networking.md).

### In Progress – Application Infrastructure

- Security groups and network access controls.
- Application Load Balancer and target group configuration.
- EC2 launch template and Auto Scaling Group.
- Application deployment and availability testing.

## End Goal

Deliver a working web application hosted on AWS, with incoming traffic distributed through an Application Load Balancer to EC2 instances running in private subnets.

The Auto Scaling Group will manage application capacity across multiple Availability Zones, providing resilience and the ability to respond to changing demand.

The completed project will demonstrate modular Terraform infrastructure, secure network design, load balancing, automated scaling and highly available application deployment.

---

**Project Status:** In Progress