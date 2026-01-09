# Flask API on AWS EC2 with Terraform

This project deploys a simple Python Flask API on AWS EC2 using Terraform for infrastructure as code.

## Project Structure

```
terraform-aws-flask-app/
├── app/
│   ├── app.py              # Flask application
│   └── requirements.txt    # Python dependencies
├── terraform/
│   ├── main.tf            # Main Terraform configuration
│   ├── variables.tf       # Variable definitions
│   ├── outputs.tf        # Output values
│   └── provider.tf       # AWS provider configuration
└── README.md
```

## Prerequisites

1. **AWS Account** with appropriate credentials configured
2. **Terraform** installed (version 1.0 or later)
3. **AWS CLI** configured with your credentials
4. **EC2 Key Pair** created in your AWS region (ap-south-1)

## Setup Instructions

### 1. Configure AWS Credentials

Ensure your AWS credentials are configured. You can use one of these methods:

```bash
# Option 1: AWS CLI configure
aws configure

# Option 2: Environment variables
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_DEFAULT_REGION=ap-south-1
```

### 2. Create EC2 Key Pair

Create an EC2 key pair in the AWS Console (ap-south-1 region) or via AWS CLI:

```bash
aws ec2 create-key-pair --region ap-south-1 --key-name flask-app-key --query 'KeyMaterial' --output text > flask-app-key.pem
chmod 400 flask-app-key.pem
```

### 3. Update Terraform Variables

Edit `terraform/variables.tf` or create a `terraform/terraform.tfvars` file:

```hcl
instance_type = "t2.micro"
key_name      = "flask-app-key"  # Replace with your key pair name
```

Or create `terraform/terraform.tfvars`:

```hcl
instance_type = "t2.micro"
key_name      = "your-key-pair-name"
```

### 4. Deploy Infrastructure

Navigate to the terraform directory and initialize Terraform:

```bash
cd terraform
terraform init
```

Review the execution plan:

```bash
terraform plan
```

Apply the configuration to create the infrastructure:

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### 5. Access the Flask Application

After deployment, Terraform will output the public IP and URL. You can access the Flask app at:

```
http://<public_ip>:5000
```

Or use the output:

```bash
terraform output flask_app_url
```

### 6. Verify Deployment

Test the endpoints:

```bash
# Home endpoint
curl http://<public_ip>:5000

# Health check endpoint
curl http://<public_ip>:5000/health
```

## Infrastructure Details

### Resources Created

- **EC2 Instance**: Ubuntu 22.04 LTS instance running the Flask application
- **Security Group**: Allows inbound traffic on:
  - Port 22 (SSH)
  - Port 5000 (Flask application)

### Application Details

- **Flask Version**: 3.0.0
- **Port**: 5000
- **Service**: Runs as a systemd service (`flask-app.service`)
- **Auto-restart**: Enabled (service restarts automatically on failure)

## Managing the Application

### SSH into the Instance

```bash
ssh -i flask-app-key.pem ubuntu@<public_ip>
```

### Check Application Status

```bash
sudo systemctl status flask-app
```

### View Application Logs

```bash
sudo journalctl -u flask-app -f
```

### Restart Application

```bash
sudo systemctl restart flask-app
```

## Cleanup

To destroy all resources created by Terraform:

```bash
cd terraform
terraform destroy
```

Type `yes` when prompted to confirm.

## Customization

### Change AWS Region

Edit `terraform/provider.tf`:

```hcl
provider "aws" {
  region = "us-east-1"  # Change to your preferred region
}
```

Note: You'll also need to create a key pair in the new region.

### Modify Flask Application

Edit `app/app.py` to add more routes or functionality. To deploy changes:

1. SSH into the instance
2. Edit `/opt/flask-app/app.py`
3. Restart the service: `sudo systemctl restart flask-app`

### Update Instance Type

Edit `terraform/variables.tf` or `terraform/terraform.tfvars`:

```hcl
instance_type = "t2.small"  # or any other instance type
```

## Troubleshooting

### Application not accessible

1. Check security group rules allow port 5000
2. Verify the instance is running: `aws ec2 describe-instances`
3. Check application logs: `sudo journalctl -u flask-app`

### SSH connection issues

1. Verify key pair name matches in `variables.tf`
2. Ensure security group allows SSH (port 22)
3. Check instance status in AWS Console

### Service not starting

1. SSH into the instance
2. Check service status: `sudo systemctl status flask-app`
3. View logs: `sudo journalctl -u flask-app -n 50`

## Security Notes

⚠️ **Important Security Considerations:**

- The current security group allows SSH (port 22) from anywhere (`0.0.0.0/0`). For production, restrict this to your IP address.
- The Flask app is exposed on port 5000 publicly. Consider using:
  - AWS Application Load Balancer
  - CloudFront CDN
  - Restrict security group to specific IPs
  - Use HTTPS with SSL/TLS certificates

## License

This project is provided as-is for educational and demonstration purposes.

