# SELVA | AWS Infrastructure Automation with Terraform

![Terraform](https://img.shields.io/badge/Terraform-Infrastructure%20as%20Code-7B42BC)
![AWS](https://img.shields.io/badge/AWS-Cloud%20Infrastructure-FF9900)
![Status](https://img.shields.io/badge/Status-Completed-success)
![Environment](https://img.shields.io/badge/Environment-Development-blue)

## Project Overview

SELVA is an early-stage premium performance running apparel brand that I am helping develop. Beyond building the brand itself, I wanted to establish a technical foundation that could support its growth and future business operations.

In my previous projects, I manually deployed SELVA's website, improved its content delivery, designed a scalable cloud architecture, and developed a serverless inventory management API.

For this project, I wanted to solve a different problem: how could I consistently deploy, maintain, modify, and recover cloud infrastructure without manually configuring every resource?

I used Terraform to automate the deployment of a highly available AWS development environment, incorporating private networking, load balancing, automatic instance replacement, configurable capacity, and infrastructure lifecycle management.

## Project Objectives

- Automate AWS infrastructure deployment using Infrastructure as Code.
- Distribute application instances across two Availability Zones.
- Keep application servers isolated from direct internet access.
- Implement load balancing and automatic instance recovery.
- Make infrastructure capacity configurable.
- Validate infrastructure consistency through Terraform state and execution plans.
- Remove development resources when they are no longer needed.

## Architecture

```mermaid
flowchart TD
    U[Website Visitors] -->|HTTP Port 80| ALB

    subgraph AWS["AWS Region: us-east-2"]
        IGW[Internet Gateway]

        subgraph VPC["SELVA VPC - 10.20.0.0/16"]

            subgraph PUBLIC["Public Subnets"]
                P1["Public Subnet A<br/>10.20.1.0/24"]
                P2["Public Subnet B<br/>10.20.2.0/24"]
                ALB[Application Load Balancer]
            end

            subgraph PRIVATE["Private Application Subnets"]
                subgraph AZA["Availability Zone A"]
                    EC1["EC2 Instance<br/>10.20.11.0/24"]
                end

                subgraph AZB["Availability Zone B"]
                    EC2["EC2 Instance<br/>10.20.12.0/24"]
                end
            end

            TG[Target Group]
            ASG[Auto Scaling Group]
            LT[EC2 Launch Template]

            ALB --> TG
            TG --> EC1
            TG --> EC2
            ASG -. Manages .-> EC1
            ASG -. Manages .-> EC2
            LT -. Configuration .-> ASG
        end

        IGW --- PUBLIC
        CW[CloudWatch CPU Metrics] -. Scaling Policy .-> ASG
    end

    TF[Terraform Configuration] -. Provisions .-> VPC
    TF -. Configures .-> ASG
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure provisioning and lifecycle management |
| HCL | Declarative infrastructure configuration |
| Amazon VPC | Network isolation |
| Amazon EC2 | Application hosting |
| Application Load Balancer | Traffic distribution and health checks |
| EC2 Auto Scaling | Capacity management and instance replacement |
| Amazon EBS | Encrypted instance storage |
| Amazon CloudWatch | CPU metrics for scaling policy |
| AWS Systems Manager Parameter Store | Amazon Linux AMI lookup |
| AWS CLI | Infrastructure verification |
| Bash | Automated application initialization |
| Python | Lightweight development web server |
| GitHub | Version control and technical documentation |

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| AWS Region | us-east-2 |
| VPC CIDR | 10.20.0.0/16 |
| Availability Zones | 2 |
| Public Subnets | 2 |
| Private Subnets | 2 |
| Instance Type | t3.micro |
| Operating System | Amazon Linux 2023 |
| Minimum Capacity | 2 |
| Desired Capacity | 2 |
| Maximum Capacity | 4 |
| CPU Scaling Target | 50% |
| Load Balancer | Internet-facing ALB |
| Application Port | 80 |
| Health Check Interval | 10 seconds |
| Storage | Encrypted 8 GiB gp3 |
| Terraform-Managed Resources | 23 |
| Terraform Data Sources | 2 |

## Implementation

### 1. Terraform Environment

I configured Terraform and the AWS provider, defined the required versions, and initialized the working directory.

I organized the infrastructure into separate configuration files rather than placing everything in a single file. This makes the project easier to understand, maintain, and expand.

I used AWS CloudShell for deployment after encountering a local AWS authentication issue. This allowed me to work with an existing authenticated AWS session without creating permanent access keys.

![Terraform Initialization](screenshots/01-terraform-initialization-validation.png)

### 2. Networking and Security

I created a dedicated VPC with two public and two private subnets distributed across two Availability Zones.

The Application Load Balancer operates in the public subnets, while the application instances remain in private subnets without public IP addresses.

I configured security groups so that incoming application traffic must pass through the load balancer.

I also avoided adding a NAT Gateway because the application did not require outbound internet connectivity. This reduced unnecessary infrastructure complexity and cost.

### 3. Automated Application Deployment

I created an EC2 launch template that defines the operating system, instance type, encrypted storage, security settings, and startup script.

The startup script automatically creates the SELVA website and configures a systemd service to run the application.

This means newly launched instances can serve the website without requiring manual installation or configuration.

### 4. Load Balancing and Auto Scaling

I configured an Application Load Balancer, target group, and Auto Scaling Group to distribute traffic and maintain application capacity.

The Auto Scaling Group maintains a baseline of two instances and is configured to support up to four.

I also configured a target-tracking scaling policy based on average CPU utilization.

### 5. Infrastructure Deployment

Before deploying the infrastructure, I formatted and validated the Terraform configuration and reviewed the execution plan.

The initial plan identified 23 resources to create.

![Terraform Execution Plan](screenshots/02-terraform-execution-plan.png)

Terraform successfully provisioned all 23 resources.

![Successful Deployment](screenshots/03-terraform-apply-success.png)

## Application Validation

After deployment, I verified that the website was accessible through the Application Load Balancer.

![SELVA Website](screenshots/04-selva-terraform-website.png)

Both application instances registered as healthy targets.

![Healthy Targets](screenshots/05-terraform-healthy-targets.png)

I also confirmed that the instances were running in separate Availability Zones without public IP addresses.

![Private Multi-AZ Instances](screenshots/06-terraform-private-multi-az-instances.png)

## Infrastructure Testing

### Traffic Distribution

I sent ten HTTP requests to the load balancer and displayed the hostname of the instance serving each request.

| Application Instance | Requests Served |
|---|---:|
| Instance in us-east-2a | 4 |
| Instance in us-east-2b | 6 |
| Total | 10 |

Both instances successfully served requests, confirming that the load balancer was distributing traffic.

This was a functional test rather than a performance or load benchmark.

![Traffic Distribution](screenshots/07-terraform-traffic-distribution.png)

### Terraform State and Idempotency

I verified that Terraform state contained 25 entries, consisting of 23 managed resources and two data sources.

I then generated another execution plan without changing the configuration.

Terraform returned:

```text
No changes. Your infrastructure matches the configuration.
```

The command returned exit code 0, confirming that no infrastructure changes were required.

![Terraform Consistency](screenshots/08-terraform-no-changes.png)

### Infrastructure Capacity Modification

To simulate preparation for a future SELVA product launch, I increased the desired application capacity from two to three instances.

Terraform identified that only the Auto Scaling Group needed to be modified.

```text
Plan: 0 to add, 1 to change, 0 to destroy.
```

![Capacity Modification Plan](screenshots/09-terraform-capacity-change-plan.png)

After applying the change, I verified that three application instances were registered as healthy targets.

![Three Healthy Instances](screenshots/10-terraform-scaled-three-instances.png)

I then restored the original two-instance configuration.

This demonstrated that infrastructure capacity could be modified through code without rebuilding the surrounding environment.

### Automatic Instance Recovery

I intentionally terminated an active application instance to test whether the Auto Scaling Group would automatically replace it.

| Instance | Result |
|---|---|
| i-0cf90ae280c0d6c59 | Terminated |
| i-0f3ad75d2e8d88c50 | Survived |
| i-09c6b45d82305b6fe | Automatically launched replacement |

The recorded replacement launch activity began approximately 1.73 seconds after the termination activity began.

This measurement represents the difference between activity start times, not the total application recovery time.

![Automatic Instance Recovery](screenshots/11-terraform-automatic-instance-recovery.png)

The replacement instance registered successfully, restoring two healthy application targets.

![Recovered Healthy Targets](screenshots/12-terraform-recovered-healthy-targets.png)

I verified that the website remained accessible after recovery and that Terraform did not require additional configuration changes.

## Testing Summary

| Test | Result |
|---|---|
| Terraform initialization and validation | Passed |
| Automated infrastructure deployment | Passed |
| Website accessibility | Passed |
| Private application networking | Passed |
| Multi-AZ instance placement | Passed |
| Load balancer health checks | Passed |
| Traffic distribution | Passed |
| Terraform state verification | Passed |
| Idempotency | Passed |
| Capacity increase | Passed |
| Capacity restoration | Passed |
| Automatic instance replacement | Passed |
| Final configuration consistency | Passed |
| Infrastructure destruction | Passed |

## Troubleshooting and Lessons Learned

### AWS Authentication

I initially attempted to configure Terraform locally on my Mac but encountered an AWS authentication issue.

Rather than creating permanent access keys as a workaround, I used AWS CloudShell and its existing authenticated session to complete the deployment.

This helped me better understand the separation between Terraform installation, AWS provider configuration, and AWS authentication.

### Instance Recovery Testing

During my first recovery attempt, I selected an instance that was already being terminated following a capacity reduction.

I recognized that this did not demonstrate automatic recovery.

I corrected the instance selection by filtering for healthy instances in the InService lifecycle state and repeated the test successfully.

This reinforced the importance of checking resource state before performing infrastructure operations.

### Terraform and Auto Scaling Responsibilities

One of the most important concepts I learned was the distinction between infrastructure configuration and runtime infrastructure management.

Terraform defines and manages the Auto Scaling Group configuration. AWS Auto Scaling manages the individual EC2 instances created by that group.

When an instance was replaced, Terraform did not need to recreate the surrounding infrastructure.

## Security Considerations

- Application instances are deployed in private subnets.
- Application instances do not have public IP addresses.
- Application traffic is restricted to the load balancer security group.
- No inbound SSH access is configured.
- Instance Metadata Service Version 2 is required.
- EBS root volumes are encrypted.
- Permanent AWS access keys are not included in the project.
- Terraform state files and saved execution plans are excluded from version control.

This is a development architecture. HTTPS, production-grade authentication, and more restrictive deployment permissions would be required before a production launch.

## Cost Management and Cleanup

I designed this environment to support temporary development and testing without maintaining unnecessary infrastructure.

Cost-conscious decisions included:

- Using t3.micro instances.
- Avoiding an unnecessary NAT Gateway.
- Maintaining a baseline of two application instances.
- Restoring baseline capacity after scaling tests.
- Using a lightweight application without external package dependencies.
- Destroying the infrastructure after completing validation.

I reviewed a Terraform destruction plan before removing the resources.

![Destruction Plan](screenshots/13-terraform-destroy-plan.png)

Terraform successfully removed all 23 managed resources.

![Successful Destruction](screenshots/14-terraform-destroy-success.png)

I also verified that no active project EC2 instances, Auto Scaling Groups, load balancers, EBS volumes, or VPCs remained.

The infrastructure configuration remains available for future deployments.

## Repository Structure

```text
aws-terraform-selva-infrastructure/
├── README.md
├── .gitignore
├── .terraform.lock.hcl
├── versions.tf
├── providers.tf
├── variables.tf
├── networking.tf
├── security.tf
├── compute.tf
├── load-balancer.tf
├── autoscaling.tf
├── outputs.tf
├── terraform.tfvars.example
├── scripts/
│   └── user-data.sh
└── screenshots/
    └── Infrastructure testing evidence
```

## Deployment Instructions

### Prerequisites

- An AWS account with appropriate deployment permissions.
- Terraform installed.
- AWS CLI installed and authenticated.
- Access to the configured AWS Region.

Deploying this infrastructure may incur AWS charges.

### Clone the Repository

```bash
git clone https://github.com/ajjaimes2018/aws-terraform-selva-infrastructure.git
cd aws-terraform-selva-infrastructure
```

### Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Review the configuration values before deployment.

### Initialize and Validate

```bash
terraform init
terraform fmt -check
terraform validate
```

### Review and Deploy

```bash
terraform plan -out=selva.tfplan
terraform apply selva.tfplan
```

### Retrieve Application URL

```bash
terraform output -raw website_url
```

### Verify Infrastructure Consistency

```bash
terraform plan -detailed-exitcode
```

### Destroy Infrastructure

When the environment is no longer required:

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

Review both deployment and destruction plans before applying them.

## Current Limitations

This project demonstrates a functional development environment rather than a complete production platform.

- The application uses HTTP rather than HTTPS.
- The Python web server is intended for development.
- Terraform state is stored locally.
- The latest Amazon Linux AMI is retrieved dynamically.
- The CPU scaling policy is configured but has not been load-tested.
- Automatic instance replacement was tested, but a complete Availability Zone failure was not simulated.
- Continuous application availability during instance failure was not measured.
- Terraform manages desired capacity, which may require additional lifecycle configuration when using dynamic production scaling.

## Future Improvements

As SELVA continues developing, I would expand this infrastructure with:

- Remote Terraform state using Amazon S3 and state locking.
- GitHub Actions for infrastructure validation and deployment.
- Reusable Terraform modules.
- Separate development, staging, and production environments.
- Route 53 DNS and ACM-managed HTTPS certificates.
- CloudWatch alarms and operational notifications.
- More restrictive infrastructure deployment permissions.
- Production application hosting and automated deployment.
- Load testing and disaster recovery exercises.
- Integration with SELVA's inventory management and future e-commerce platform.

## SELVA Cloud Portfolio

This project is part of a broader initiative to develop SELVA's technical infrastructure.

| Project | Focus |
|---|---|
| [01 - EC2 Website](https://github.com/ajjaimes2018/aws-ec2-selva-website) | Initial website deployment |
| [02 - S3 and CloudFront](https://github.com/ajjaimes2018/aws-s3-cloudfront-selva-website) | Secure and efficient content delivery |
| [03 - Scalable Architecture](https://github.com/ajjaimes2018/aws-scalable-selva-architecture) | Multi-AZ infrastructure and database connectivity |
| [04 - Serverless Inventory API](https://github.com/ajjaimes2018/aws-serverless-selva-inventory) | Inventory management backend |
| 05 - Terraform Infrastructure | Infrastructure automation and lifecycle management |

## Conclusion

Building this project helped me understand how Infrastructure as Code supports more consistent, maintainable, and repeatable cloud environments.

Rather than manually rebuilding SELVA's infrastructure whenever requirements change, I now have a configurable foundation that can be deployed, modified, tested, and removed through code.

My goal is to continue developing SELVA's technical infrastructure alongside the business while applying the same architectural principles to real business and customer requirements.

## Author

**Abel Jaimes**

Computer Science | Business Administration | AWS Cloud Architecture

- [GitHub](https://github.com/ajjaimes2018)
- [LinkedIn](https://www.linkedin.com/in/a-jaimes18/)
