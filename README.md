# AWS CloudWatch CPU Monitoring and SNS Email Alert System

## Project Overview

This project demonstrates how to build an automated EC2 monitoring and alerting solution on AWS using **Terraform (Infrastructure as Code), Amazon CloudWatch, Amazon SNS and AWS Systems Manager (SSM)**.

The solution monitors CPU utilisation on an Amazon EC2 instance and automatically sends an email notification when CPU utilisation exceeds 80%.

The infrastructure is provisioned and managed entirely through Terraform, while AWS Systems Manager provides secure remote administration without requiring inbound SSH access.

The project also demonstrates end-to-end testing by deliberately generating high CPU utilisation, triggering the CloudWatch alarm, receiving an SNS email notification and verifying that the alarm returns to its normal state after CPU utilisation decreases.

## Architecture

### Architecture Diagram

![AWS CloudWatch CPU Monitoring Architecture](screenshots/architecture.png)

### Architecture Components

1. **Amazon VPC:** Provides an isolated network environment for the monitoring infrastructure.
2. **Public Subnet:** Hosts the EC2 monitoring instance.
3. **Internet Gateway:** Provides internet connectivity for the public subnet.
4. **Amazon EC2:** Runs Amazon Linux 2023 and provides the workload being monitored.
5. **AWS IAM Role:** Grants the EC2 instance permission to communicate with AWS Systems Manager.
6. **AWS Systems Manager:** Enables secure remote administration and CPU load testing without SSH access.
7. **Amazon CloudWatch:** Collects EC2 CPU utilisation metrics and evaluates them against the configured threshold.
8. **Amazon SNS:** Distributes CloudWatch alarm and recovery notifications through email.

### Monitoring Workflow

```text
              AWS Cloud Infrastructure
                       |
                       v
                 Amazon EC2
                       |
                       v
             CPUUtilization Metric
                       |
                       v
               Amazon CloudWatch
                       |
                CPU > 80%?
                       |
                Yes    |    No
                 |          |
                 v          v
             ALARM         OK
                 |
                 v
             Amazon SNS
                 |
                 v
             Email Alert
                 |
                 v
           Email Notification
```

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Compute infrastructure |
| Amazon VPC | Network isolation |
| Public Subnet | EC2 network placement |
| Internet Gateway | Internet connectivity |
| AWS IAM | Identity and access management |
| AWS Systems Manager | Secure instance administration |
| Amazon CloudWatch | CPU monitoring and alarm management |
| Amazon SNS | Email notifications |
| Terraform | Infrastructure as Code |
| Amazon Linux 2023 | EC2 operating system |
| AWS CLI | Infrastructure verification and testing |
| PowerShell | Local administration and Terraform execution |

## Infrastructure Configuration

The project provisions the following AWS resources:

| Resource | Configuration |
|---|---|
| AWS Region | us-east-1 |
| VPC CIDR | 10.50.0.0/16 |
| Public Subnet CIDR | 10.50.1.0/24 |
| Availability Zone | us-east-1a |
| EC2 Instance | t3.micro |
| Operating System | Amazon Linux 2023 |
| Root Volume | 8 GB encrypted gp3 |
| CloudWatch Alarm | EC2-CPU-Above-80 |
| Metric | CPUUtilization |
| Namespace | AWS/EC2 |
| Threshold | 80% |
| Evaluation Period | 1 |
| Metric Period | 300 seconds |
| Statistic | Average |
| SNS Topic | cpu-utilization-topic |
| Notification Protocol | Email |

## Project Structure

```text
cloudwatch-cpu-alarm/
│
├── terraform/
│   ├── provider.tf
│   ├── main.tf
│   ├── networking.tf
│   ├── iam.tf
│   ├── sns_alarm.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars
│
├── screenshots/
│   ├── architecture.png
│   ├── 01-terraform-apply.png
│   ├── 02-ec2-running.png
│   ├── 03-sns-confirmed.png
│   ├── 04-cloudwatch-alarm.png
│   ├── 05-cpu-99-percent.png
│   ├── 06-alarm-email.png
│   └── 07-alarm-recovered-ok.png
│
└── README.md
```

## Terraform Implementation

### 1. Configure AWS Provider

Terraform uses the AWS provider to provision and manage the infrastructure in the `us-east-1` region.

### 2. Create Networking Infrastructure

Terraform provisions:

- A dedicated VPC.
- A public subnet.
- An Internet Gateway.
- A public route table.
- A route table association.
- An EC2 security group with outbound connectivity.

### 3. Configure IAM and Systems Manager

An IAM role is attached to the EC2 instance through an instance profile.

The role uses the AWS-managed policy:

`AmazonSSMManagedInstanceCore`

This allows Systems Manager to manage the instance without requiring SSH access or manually managing SSH keys.

### 4. Deploy the EC2 Instance

Terraform provisions an Amazon Linux 2023 EC2 instance using the `t3.micro` instance type.

The instance has:

- An encrypted 8 GB gp3 root volume.
- An IAM instance profile for Systems Manager.
- A public IP address.
- Terraform-managed tags.

### 5. Configure SNS Email Notifications

Terraform creates an SNS topic named:

`cpu-utilization-topic`

An email subscription is associated with the topic.

The email endpoint must be confirmed before SNS can deliver notifications.

### 6. Configure CloudWatch CPU Alarm

The CloudWatch alarm monitors the EC2 `CPUUtilization` metric.

The alarm configuration includes:

- Metric namespace: `AWS/EC2`
- Metric name: `CPUUtilization`
- Comparison operator: `GreaterThanThreshold`
- Threshold: `80`
- Evaluation periods: `1`
- Datapoints to alarm: `1`
- Period: `300` seconds
- Statistic: `Average`

When CPU utilisation exceeds 80%, CloudWatch changes the alarm state from `OK` to `ALARM` and publishes a notification to SNS.

The SNS topic is also configured as the recovery action, allowing an email notification when the alarm returns to `OK`.

## Deployment Instructions

### Prerequisites

Install and configure:

- Terraform CLI
- AWS CLI
- An AWS account
- An AWS IAM identity with permissions to create the required resources

Configure AWS CLI credentials:

```powershell
aws configure
```

Verify the AWS identity:

```powershell
aws sts get-caller-identity
```

### Step 1: Clone the Repository

```powershell
git clone https://github.com/scottobiaya/cloudwatch-cpu-alarm.git
```

Navigate into the Terraform directory:

```powershell
cd cloudwatch-cpu-alarm/terraform
```

### Step 2: Initialise Terraform

```powershell
terraform init
```

### Step 3: Validate Terraform Configuration

```powershell
terraform validate
```

### Step 4: Review the Deployment Plan

```powershell
terraform plan
```

### Step 5: Deploy the Infrastructure

```powershell
terraform apply
```

Review the plan and approve the deployment.

### Step 6: Confirm Terraform Outputs

```powershell
terraform output
```

The deployment outputs include the EC2 instance ID, public IP, VPC ID, subnet ID, SNS topic ARN and CloudWatch alarm name.

## Testing and Validation

The project was tested end-to-end using AWS Systems Manager to generate CPU load on the EC2 instance.

### Test 1: Verify Systems Manager Connectivity

```powershell
aws ssm describe-instance-information `
  --region us-east-1 `
  --output table
```

**Expected result:** The EC2 instance reports `Online`.

### Test 2: Generate CPU Load

The CPU load was generated remotely using the AWS-RunShellScript Systems Manager document.

The test used CPU-intensive processes with an automatic timeout to avoid leaving the workload running indefinitely.

### Test 3: Verify CloudWatch Alarm

```powershell
aws cloudwatch describe-alarms `
  --region us-east-1 `
  --alarm-names EC2-CPU-Above-80 `
  --output table
```

**Observed result:**

CPU utilisation reached approximately **99.55%**, exceeding the configured 80% threshold.

CloudWatch successfully transitioned the alarm:

`OK → ALARM`

### Test 4: Verify SNS Email Notification

An email notification was successfully received at the confirmed SNS email endpoint.

The notification included:

- CloudWatch alarm name.
- AWS account and region.
- EC2 instance ID.
- CPU utilisation measurement.
- Configured threshold.
- Alarm state transition.
- Timestamp of the event.

### Test 5: Verify Recovery

After the CPU load test completed, CPU utilisation decreased.

The final CloudWatch evaluation recorded approximately **76.99% CPU utilisation**.

The alarm successfully transitioned:

`ALARM → OK`

The recovery action was configured to publish to the same SNS topic.

### Test Results

| Test | Expected Result | Actual Result |
|---|---|---|
| Terraform deployment | Successful | Passed |
| EC2 provisioning | Running | Passed |
| SSM connectivity | Online | Passed |
| SNS email confirmation | Confirmed | Passed |
| CPU threshold test | Above 80% | 99.55% |
| CloudWatch alarm | ALARM | Passed |
| SNS alarm email | Received | Passed |
| CPU recovery | Below 80% | 76.99% |
| CloudWatch recovery | OK | Passed |

## Security Considerations

The project implements several security practices:

- Infrastructure is deployed within a dedicated VPC.
- EC2 administration uses AWS Systems Manager rather than inbound SSH.
- IAM roles provide instance-level AWS permissions.
- The EC2 root volume is encrypted.
- Terraform manages the infrastructure configuration.
- No AWS access keys or passwords should be committed to GitHub.
- The `terraform.tfvars` file should be excluded from public repositories if it contains personal information.

## Skills Demonstrated

This project demonstrates practical experience with:

- AWS infrastructure provisioning.
- Terraform Infrastructure as Code.
- VPC and subnet configuration.
- EC2 deployment and administration.
- IAM roles and instance profiles.
- AWS Systems Manager.
- CloudWatch metrics and alarms.
- SNS notification services.
- Infrastructure validation and troubleshooting.
- Automated monitoring and alerting.
- End-to-end testing and operational verification.

## Future Improvements

Potential enhancements include:

- Deploying CloudWatch dashboards for multiple EC2 instances.
- Monitoring memory and disk utilisation using the CloudWatch Agent.
- Introducing multiple alarm thresholds for different severity levels.
- Integrating notifications with AWS Lambda or incident management tools.
- Extending the Terraform configuration to support multiple environments.
- Implementing remote Terraform state storage and locking.

## Author

**Scott Obiaya**

Cloud Infrastructure | AWS | Terraform | Infrastructure as Code

GitHub: [https://github.com/scottobiaya](https://github.com/scottobiaya)

---

**Project Outcome:** Successfully deployed and tested an automated AWS EC2 CPU monitoring and email alerting solution using Terraform, CloudWatch, SNS and Systems Manager. The system detected CPU utilisation of approximately 99.55%, delivered an email alert and subsequently returned to the normal `OK` state after CPU utilisation dropped below the configured threshold.