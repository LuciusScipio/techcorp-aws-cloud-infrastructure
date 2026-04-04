---

# TechCorp Cloud Infrastructure Deployment(AWS)

## Project Overview
This project provisions a highly available, secure and scalable multi-tier web architecture on AWS using Terraform. It was developed as part of the Semester 3 Month 1 Assessment for the Cloud Engineering course I'm enrolled in at AltSchool Africa simulating a job to be done by a Junior Cloud Engineer at a fictional company called TechCorp.

### Architecture Highlights
* **High Availability:** Resources are distributed across two Availability Zones (AZs).
* **Network Isolation:** Public subnets for external-facing resources (ALB/Bastion) and private subnets for application and database layers.
* **Security:** Implements a Bastion Host for administrative access and layered Security Groups to enforce the principle of least privilege.
* **Load Balancing:** An Application Load Balancer (ALB) handles incoming HTTP traffic and distributes it across web servers.

---

## Prerequisites
Before deploying, ensure you have the following installed and configured:
* **Terraform** (v1.0 or higher)
* **AWS CLI** (configured with appropriate IAM permissions)
* **An AWS Key Pair** (needed for SSH access) 

---

## File Structure
```text
terraform-assessment/
├── main.tf                 # Core infrastructure resources 
├── variables.tf            # Variable declarations
├── outputs.tf              # VPC ID, ALB DNS, and Bastion IP
├── terraform.tfvars.example # Template for user-specific values
├── user_data/
   ├── web_server_setup.sh # Apache & Instance ID setup script 
   └── db_server_setup.sh  # PostgreSQL installation script 
└── README.md              # Project documentation
```

---

## Deployment Steps

### 1. Configuration
Clone the repository and create your local variables file:
```bash
cp terraform.tfvars.example variables.tf
```
Edit `terraform.tfvars.example` and provide your specific `key_name` and `my_ip` (e.g., `1.2.3.4/32`).

### 2. Initialization
Initialize the Terraform working directory to download providers:
```bash
terraform init
```

### 3. Plan & Review
Generate an execution plan to verify the resources (approx. 24 resources will be created):
```bash
terraform plan
```

### 4. Apply
Deploy the infrastructure to your AWS account:
```bash
terraform apply --auto-approve
```

---

## Accessing the Infrastructure

### Web Application
Access the application using the Load Balancer DNS name provided in the Terraform outputs:
`http://<alb_dns_name>`
*Refresh the page to see the Load Balancer switch between Instance IDs.*

### Administrative Access (SSH)
1. **Connect to Bastion:**
   ```bash
   ssh -i "your-key.pem" ec2-user@<bastion_public_ip>
   ```

   Bastion Server Public IP is provided in the Terraform outputs: `bastion_public_ip`
2. **Connect to Web/DB Servers (from Bastion):**
   ```bash
   ssh ec2-user@<private_ip>
   # Use password: TechCorp2026!
   ```

   Database Server Private IP is provided in the Terraform outputs: `db_private_ip`
**Access Credentials**

For the purpose of this assessment, the Web and Database servers have been configured to allow password authentication from the Bastion Host.


Note: In a production environment, password authentication would be disabled in favor of SSH Key Pairs or AWS Systems Manager (SSM).

### Database Verification
Once logged into the DB server, verify PostgreSQL:
```bash
sudo systemctl status postgresql
sudo -u postgres psql
\conninfo
```

---

## Cleanup
To avoid ongoing AWS costs, destroy all provisioned resources:
```bash
terraform destroy --auto-approve
```
