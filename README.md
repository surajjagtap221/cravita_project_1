# cravita_project_1
## Secure Private Infrastructure Deployment with Bastion Access and IAM Role Based Architecture
# Secure AWS Infrastructure Deployment with Bastion Access and IAM Roles

## Project Overview

This project implements a secure AWS infrastructure for hosting an
application server without exposing the application server directly to
the public internet.

The architecture follows a layered network and security model in which:

-   Application workloads run in private subnets.
-   A Bastion Host in a public subnet provides controlled SSH access.
-   The private EC2 instance has no public IP address.
-   Network traffic is separated using public and private route tables.
-   A NAT Gateway provides controlled outbound internet access from
    private subnets.
-   An Internet Gateway provides internet connectivity for public
    resources.
-   An IAM Role provides the private EC2 instance with access to Amazon
    S3 without storing AWS access keys on the server.
-   Nginx is used as a reverse proxy to forward web requests to the
    private application server.
-   Infrastructure is provisioned using Terraform.

The project is designed to demonstrate the core security principles of
network isolation, least privilege, controlled administrative access,
and identity-based AWS access.

------------------------------------------------------------------------

## Architecture

The infrastructure consists of one custom VPC containing two public
subnets and two private subnets.

### Network Components

  Component                    Configuration
  ---------------------------- ----------------
  VPC                          1 custom VPC
  Public Subnets               2
  Private Subnets              2
  Public Route Table           1
  Private Route Table          1
  Internet Gateway             1
  NAT Gateway                  1
  Bastion Host                 1 EC2 instance
  Private Application Server   1 EC2 instance
  S3 Bucket                    1
  IAM Role                     1
  Reverse Proxy                Nginx

### High-Level Traffic Flow

``` text
Developer / User
       |
       | SSH
       v
   Internet
       |
       v
Internet Gateway
       |
       v
Bastion Host
(Public Subnet)
       |
       | SSH / Port 22
       v
Private EC2
(Private Subnet)
       |
       | IAM Role
       v
Amazon S3

Private EC2
     |
     | Outbound Internet
     v
NAT Gateway
     |
     v
Internet Gateway
     |
     v
Internet
```

For web traffic, Nginx on the Bastion Host can act as a reverse proxy
and forward HTTP requests to the private application server.

------------------------------------------------------------------------

## Network Design

### VPC

A dedicated VPC is created to provide an isolated network boundary for
the project.

Example CIDR:

``` text
10.0.0.0/16
```

### Public Subnets

Two public subnets are created across separate Availability Zones.

Public subnets have a route to the Internet Gateway.

``` text
Public Subnet 1
Public Subnet 2
        |
        v
Public Route Table
        |
        v
Internet Gateway
        |
        v
Internet
```

The Bastion Host is deployed in a public subnet because it requires
controlled inbound SSH access from the administrator's network.

### Private Subnets

Two private subnets are created for application workloads.

Private subnets do not have a direct route to the Internet Gateway.

Outbound internet traffic is routed through the NAT Gateway.

``` text
Private EC2
     |
     v
Private Route Table
     |
     v
NAT Gateway
     |
     v
Internet Gateway
     |
     v
Internet
```

This prevents the private application server from receiving unsolicited
inbound internet connections.

------------------------------------------------------------------------

## Bastion Host

The Bastion Host is the controlled administrative entry point into the
private network.

Security design:

-   Located in a public subnet.
-   Has a public IP address.
-   SSH is allowed only from the administrator's trusted IP address.
-   Password-based SSH authentication is disabled.
-   Key-based SSH authentication is used.
-   The Bastion Host is used to reach the private EC2 instance.

Access flow:

``` text
Administrator
     |
     | SSH
     v
Bastion Host
     |
     | SSH
     v
Private EC2
```

The private EC2 instance is not directly reachable from the public
internet.

------------------------------------------------------------------------

## Private Application Server

The application server is deployed in a private subnet.

Security properties:

-   No public IP address.
-   No direct internet inbound route.
-   SSH access is permitted only from the Bastion Host security group or
    trusted Bastion network path.
-   Nginx is installed for web serving/reverse proxy functionality.
-   AWS access is performed through an attached IAM Role instead of
    static access keys.

The private server uses the NAT Gateway only when outbound internet
access is required.

------------------------------------------------------------------------

## Security Groups

Security Groups provide instance-level network filtering.

### Bastion Security Group

Expected inbound access:

  ------------------------------------------------------------------------
  Protocol                          Port Source           Purpose
  ---------------- --------------------- ---------------- ----------------
  TCP                                 22 Administrator IP SSH
                                                          administration

  TCP                                 80 Required public  HTTP/reverse
                                         source           proxy, if
                                                          applicable
  ------------------------------------------------------------------------

SSH should not be exposed to `0.0.0.0/0` in the production design.

### Private Instance Security Group

Expected inbound access:

  --------------------------------------------------------------------------
  Protocol                          Port Source             Purpose
  ---------------- --------------------- ------------------ ----------------
  TCP                                 22 Bastion Security   Administrative
                                         Group              SSH

  TCP                                 80 Bastion/approved   Application HTTP
                                         application source traffic
  --------------------------------------------------------------------------

The private security group should not allow unrestricted SSH access from
the internet.

------------------------------------------------------------------------

## IAM Role and S3 Access

The private EC2 instance uses an IAM Role through an EC2 Instance
Profile.

This removes the need to store AWS access keys on the server.

Access model:

``` text
Private EC2
     |
     v
EC2 Instance Profile
     |
     v
IAM Role
     |
     v
S3 Permissions
     |
     v
Amazon S3
```

The IAM Role should follow least-privilege principles. For production
use, permissions should be restricted to the required S3 bucket and
required actions instead of granting unrestricted S3 access.

Example intended access:

``` text
s3:ListBucket
s3:GetObject
```

No long-lived AWS access key or secret access key is required on the EC2
instance.

Verification can be performed from the private instance using the AWS
CLI:

``` bash
aws sts get-caller-identity
```

and, where permitted:

``` bash
aws s3 ls s3://<bucket-name>
```

------------------------------------------------------------------------

## S3 Bucket

The project uses an S3 bucket for object storage and demonstrates access
from the private EC2 instance using the IAM Role.

Example bucket:

``` text
cravita-internship-project-1
```

The bucket can contain application assets such as images used by the
sample web application.

For production environments, public bucket access should generally be
avoided. Private S3 access through IAM permissions is preferred.

------------------------------------------------------------------------

## Nginx Reverse Proxy

Nginx is configured on the Bastion Host to forward HTTP requests to the
private application server.

Example flow:

``` text
Client
  |
  | HTTP
  v
Bastion Host / Nginx
  |
  | proxy_pass
  v
Private EC2
  |
  v
Application
```

The reverse proxy configuration separates the public-facing entry point
from the private application workload.

------------------------------------------------------------------------

## Infrastructure as Code

Terraform is used to provision and manage the AWS infrastructure.

The infrastructure code is maintained under:

``` text
infrastructure_Code/
```

Terraform is responsible for defining resources such as:

-   VPC
-   Subnets
-   Route Tables
-   Internet Gateway
-   NAT Gateway
-   Security Groups
-   EC2 instances
-   IAM Role and Instance Profile
-   S3 resources

Terraform provides repeatability and allows infrastructure changes to be
reviewed and managed as code.

------------------------------------------------------------------------

## Project Directory

``` text
CRAVITA_PROJECT_1/
|
+-- Images/
|   +-- 01-architecture.png
|   +-- 02-vpc-subnet-rt-igw-nat.png
|   +-- 03-bastion-Host-instance.png
|   +-- 04-bastion-security-group.png
|   +-- 05-private-instance.png
|   +-- 06-private-security-group.png
|   +-- 07-iam-role.png
|   +-- 08-iam-role-attachment.png
|   +-- 09-iam_role_access_flow.jpeg
|   +-- 10-s3-bucket.png
|   +-- 11-s3-bucket-permission.png
|   +-- 12-s3-server-access.png
|   +-- 13-accessed-through-internet.png
|   +-- 13-nginx-proxy.png
|
+-- infrastructure_Code/
|   +-- modules/
|   |   +-- ec2/
|   |   |   +-- main.tf
|   |   |   +-- nginx.txt
|   |   |   +-- outout.tf
|   |   |   +-- variables.tf
|   |   +-- iam/
|   |   |   +-- main.tf
|   |   |   +-- outout.tf
|   |   |   +-- variables.tf
|   |   +-- s3/
|   |   |   +-- main.tf
|   |   |   +-- outout.tf
|   |   |   +-- variables.tf
|   |   +-- vpc/
|   |   |   +-- main.tf
|   |   |   +-- outout.tf
|   |   |   +-- variables.tf
|   +-- backend.tf
|   +-- main.tf
|   +-- provider.tf
|   +-- variable.tf
|   +-- versions.tf
+-- .gitignore
+-- LICENCSE
+-- README.md

```

------------------------------------------------------------------------

# Implementation Evidence

The following screenshots document the completed implementation and
security validation.

## 1. Architecture

![AWS Architecture](Images/01-architecture.png)

Complete architecture showing the VPC, public and private subnets,
routing, Bastion Host, private instance, NAT Gateway, Internet Gateway,
S3 and IAM access flow.

## 2. VPC, Subnets, Route Tables, Internet Gateway and NAT Gateway

![VPC Network Architecture](Images/02-vpc-subnet-rt-igw-nat.png)

Demonstrates the network foundation consisting of one VPC, two public
subnets, two private subnets, public and private route tables, an
Internet Gateway and a NAT Gateway.

## 3. Bastion Host Instance

![Bastion Host](Images/03-bastion-Host-instance.png)

Shows the Bastion Host deployed in the public subnet with public
connectivity.

## 4. Bastion Security Group

![Bastion Security Group](Images/04-bastion-security-group.png)

Shows the inbound security rules configured for the Bastion Host.

## 5. Private EC2 Instance

![Private EC2 Instance](Images/05-private-instance.png)

Shows the application server deployed in the private subnet without a
public IP address.

## 6. Private Instance Security Group

![Private Security Group](Images/06-private-security-group.png)

Shows the network access rules protecting the private application
server.

## 7. IAM Role

![IAM Role](Images/07-iam-role.png)

Shows the IAM Role created for EC2-based AWS access.

## 8. IAM Role Attached to EC2

![IAM Role Attachment](Images/08-iam-role-attachment.png)

Shows the IAM Role/Instance Profile attached to the private EC2
instance.

## 9. IAM-Based S3 Access Flow

![IAM S3 Access](Images/09-iam_role_access_flow.jpeg)

Demonstrates the identity-based access flow between the private EC2
instance, IAM Role and Amazon S3.

## 10. S3 Bucket

![S3 Bucket](Images/10-s3-bucket.png)

Shows the S3 bucket and stored objects used by the project.

## 11. S3 Bucket Permissions

![S3 Bucket Permissions](Images/11-s3-bucket-permission.png)

Shows the bucket-level permissions configured for the project.

## 12. S3 Access from Private Server

![S3 Server Access](Images/12-s3-server-access.png)

Demonstrates that the private EC2 instance can access S3 using its IAM
Role without storing static AWS credentials.

## 13. Application Access Through Internet

![Internet Application Access](Images/13-accessed-through-internet.png)

Demonstrates access to the application through the configured public
entry point while the application server remains private.

## 14. Nginx Reverse Proxy

![Nginx Reverse Proxy](Images/13-nginx-proxy.png)

Shows the Nginx reverse proxy configuration forwarding requests to the
private application server.

------------------------------------------------------------------------

# Security Validation

The implementation satisfies the primary security objectives of the
project.

  Requirement                                        Implementation
  -------------------------------------------------- ----------------
  Application server in private subnet               Implemented
  Private server has no public IP                    Implemented
  Direct internet access to private server blocked   Implemented
  Bastion Host used for SSH access                   Implemented
  Bastion deployed in public subnet                  Implemented
  Key-based SSH authentication                       Implemented
  Password-based SSH disabled                        Implemented
  Security Groups used for network isolation         Implemented
  Private subnet outbound access through NAT         Implemented
  EC2 IAM Role used for AWS access                   Implemented
  Static AWS credentials avoided on server           Implemented
  S3 access from private EC2                         Implemented
  Nginx reverse proxy                                Implemented
  Infrastructure managed with Terraform              Implemented

------------------------------------------------------------------------

# Security Design Decisions

### 1. Private Application Server

The application server is placed in a private subnet and does not
receive a public IP address. This prevents direct inbound access from
the internet.

### 2. Bastion-Based Administration

Administrative SSH access is centralized through a Bastion Host rather
than exposing the application server.

### 3. Least-Privilege Network Access

Security Groups restrict inbound traffic to only the required sources
and ports.

### 4. NAT for Outbound Connectivity

The private subnet uses a NAT Gateway for required outbound internet
access while preventing direct inbound internet connections.

### 5. IAM Roles Instead of Access Keys

The EC2 instance receives AWS permissions through an IAM Role. This
avoids storing long-lived credentials on the server.

### 6. Infrastructure as Code

Terraform provides consistent, repeatable and auditable infrastructure
deployment.

------------------------------------------------------------------------

# Lessons Learned

This project demonstrates the practical implementation of several AWS
security principles:

1.  Public and private workloads should be separated at the network
    layer.
2.  A private EC2 instance should not require a public IP merely for
    administration.
3.  Bastion Hosts provide a controlled administrative entry point,
    although modern production environments may use AWS Systems Manager
    Session Manager to eliminate the need for SSH exposure.
4.  Security Groups should allow only the required traffic and trusted
    sources.
5.  IAM Roles are safer than storing long-lived AWS access keys on EC2
    instances.
6.  NAT Gateway provides outbound connectivity for private workloads
    without making those workloads directly internet reachable.
7.  Terraform enables infrastructure to be version-controlled,
    reproducible and auditable.
8.  Application access and administrative access should be treated as
    separate security paths.

------------------------------------------------------------------------

# Technologies Used

-   Amazon VPC
-   Amazon EC2
-   Amazon S3
-   AWS IAM
-   Internet Gateway
-   NAT Gateway
-   Route Tables
-   Security Groups
-   Nginx
-   Ubuntu Linux
-   Terraform
-   AWS CLI
-   Git

------------------------------------------------------------------------

# Conclusion

The completed infrastructure demonstrates a secure AWS deployment
pattern in which the application server is isolated inside private
subnets, administrative access is controlled through a Bastion Host,
outbound connectivity is provided through a NAT Gateway, and AWS service
access is performed using IAM Roles rather than hardcoded credentials.

The architecture provides a practical foundation for understanding AWS
network security, identity-based access control, private workloads and
Infrastructure as Code.

For a production environment, further improvements could include AWS
Systems Manager Session Manager instead of SSH Bastion access, private
VPC endpoints for AWS services, centralized logging and monitoring,
encryption, automated security scanning, and more granular IAM policies.


