# TechCorp Cloud Infrastructure Deployment(AWS)



## Project Overview
This project provisions a highly available, secure and scalable multi-tier web architecture on AWS using Terraform. Simulating a job to be done by a Cloud Engineer at a fictional company called TechCorp.

### Architecture Highlights
* **High Availability:** Resources are distributed across two Availability Zones (AZs).
* **Network Isolation:** Public subnets for external-facing resources (ALB/Bastion) and private subnets for application and database layers. Outbound internet access for private instances is routed through dedicated NAT Gateways in each public subnet.
* **Security:** Implements a Bastion Host for administrative access and layered Security Groups to enforce the principle of least privilege.
* **Load Balancing:** An Application Load Balancer (ALB) handles incoming HTTP/HTTPS traffic and distributes it across web servers.
* **Secure Administration:** A Bastion Host with an Elastic IP in the public subnet serves as the sole SSH  jump box for administrative access to the private web and database instances.

* ## TechCorp cloud infrastructure architecture diagram
![Architecture](./diagram/TechCorp_AWS_infrastructure.jpeg)

This infrastructure provisions a highly available, multi-AZ AWS environment using Terraform:

---

## Prerequisites
Before deploying, ensure you have the following installed and configured:
* **Terraform** (v1.0 or higher)
* **AWS CLI** (configured with appropriate IAM permissions)
* **An AWS Key Pair** (needed for SSH access)
* Web server and Database **secrets** in AWS Secrets Manager (needed for ssh access from Bastion server)

---
### Setting up Secrets in AWS Secrets Manager

In the AWS Console (or via CLI), store a new secret (e.g., named techcorp/webserver/credentials) as **Other type of secret** with a JSON key-value pair:

```bash
{
  "EC2_USER_PASSWORD": "YourSuperSecretPassword",
}
```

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
      1. Ensure Required Tools Are on the Bastion
         On the bastion host, make sure `aws-cli`, `jq`, `sshpass` (needed to pass an SSH password non-interactively), and your DB client (`postgresql` or `mariadb/mysql`) are installed:
         
               ```bash
               sudo yum install -y aws-cli jq sshpass postgresql15
               ```

      2. Load the Secrets Into Your Bastion Session

          After connecting to your bastion host, fetch the secret into temporary environment variables (replace us-east-1 with your region):
         ```bash
         SECRET_JSON=$(aws secretsmanager get-secret-value \
           --secret-id techcorp/webserver/credentials \
           --region us-east-1 \
           --query SecretString \
           --output text)
         export EC2_USER_PASSWORD=$(echo "$SECRET_JSON" | jq -r '.EC2_USER_PASSWORD')
         unset SECRET_JSON
         ```
      3.  Log In to the Web Server (SSH)
         Connect to the web server's private IP using `sshpass -e` (which reads `SSHPASS` safely from the environment):

            ```bash
            SSHPASS="$EC2_USER_PASSWORD" sshpass -e ssh -o StrictHostKeyChecking=no ec2-user@<WEBSERVER_PRIVATE_IP>
            ```
      5.  Log In to the Database Server (SSH)
         Connect to the Database's private IP using `sshpass -e`:
    
            ```bash
            SSHPASS="$DB_SSH_PASS" sshpass -e ssh -o StrictHostKeyChecking=no ec2-user@<DB_SERVER_PRIVATE_IP>
            ```

   Database Server and Web Server Private IP is provided in the Terraform outputs: `db_private_ip` `web_private_ips`
**Access Credentials**

For the purpose of this assessment, the Web and Database servers have been configured to allow password authentication from the Bastion Host.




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
