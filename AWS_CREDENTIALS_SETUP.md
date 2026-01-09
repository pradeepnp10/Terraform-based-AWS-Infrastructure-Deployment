# AWS Credentials Configuration Guide

This guide explains how to configure AWS credentials for Terraform to deploy your Flask application.

## Prerequisites

Before configuring credentials, you need:
1. An **AWS Account** (sign up at https://aws.amazon.com/)
2. An **IAM User** with programmatic access
3. **Access Key ID** and **Secret Access Key**

## Step 1: Create IAM User and Access Keys

### Option A: Using AWS Console (Recommended for beginners)

1. **Log in to AWS Console**
   - Go to https://console.aws.amazon.com/
   - Sign in with your AWS account

2. **Navigate to IAM**
   - Search for "IAM" in the top search bar
   - Click on "IAM" service

3. **Create a New User**
   - Click "Users" in the left sidebar
   - Click "Create user" button
   - Enter a username (e.g., `terraform-user`)
   - Click "Next"

4. **Set Permissions**
   - Select "Attach policies directly"
   - For this project, attach these policies:
     - `AmazonEC2FullAccess` (to create EC2 instances)
     - `AmazonVPCFullAccess` (to manage security groups)
   - Click "Next" and then "Create user"

5. **Create Access Keys**
   - Click on the user you just created
   - Go to "Security credentials" tab
   - Scroll to "Access keys" section
   - Click "Create access key"
   - Select "Command Line Interface (CLI)" as use case
   - Check the confirmation box and click "Next"
   - Click "Create access key"
   - **IMPORTANT**: Download or copy both:
     - **Access Key ID**
     - **Secret Access Key**
   - ⚠️ **You won't be able to see the Secret Access Key again!**

### Option B: Using AWS CLI (If you already have admin access)

```bash
# Create IAM user
aws iam create-user --user-name terraform-user

# Attach policies
aws iam attach-user-policy --user-name terraform-user --policy-arn arn:aws:iam::aws:policy/AmazonEC2FullAccess
aws iam attach-user-policy --user-name terraform-user --policy-arn arn:aws:iam::aws:policy/AmazonVPCFullAccess

# Create access key
aws iam create-access-key --user-name terraform-user
```

## Step 2: Configure AWS Credentials

You have several options to configure credentials. Choose the method that works best for you:

### Method 1: AWS CLI Configuration (Recommended)

This is the easiest and most common method:

```bash
# Install AWS CLI if not already installed
# macOS:
brew install awscli

# Linux:
# sudo apt-get install awscli  # Ubuntu/Debian
# sudo yum install awscli       # Amazon Linux/RHEL

# Configure AWS CLI
aws configure
```

You'll be prompted to enter:
```
AWS Access Key ID [None]: YOUR_ACCESS_KEY_ID
AWS Secret Access Key [None]: YOUR_SECRET_ACCESS_KEY
Default region name [None]: ap-south-1
Default output format [None]: json
```

This creates two files:
- `~/.aws/credentials` - Contains your access keys
- `~/.aws/config` - Contains your region and output format

**Verify the configuration:**
```bash
aws sts get-caller-identity
```

You should see output with your AWS account ID and user ARN.

### Method 2: Environment Variables

Set environment variables in your terminal:

```bash
# macOS/Linux
export AWS_ACCESS_KEY_ID=your_access_key_id_here
export AWS_SECRET_ACCESS_KEY=your_secret_access_key_here
export AWS_DEFAULT_REGION=ap-south-1

# Windows (PowerShell)
$env:AWS_ACCESS_KEY_ID="your_access_key_id_here"
$env:AWS_SECRET_ACCESS_KEY="your_secret_access_key_here"
$env:AWS_DEFAULT_REGION="ap-south-1"

# Windows (Command Prompt)
set AWS_ACCESS_KEY_ID=your_access_key_id_here
set AWS_SECRET_ACCESS_KEY=your_secret_access_key_here
set AWS_DEFAULT_REGION=ap-south-1
```

**To make it permanent (macOS/Linux):**
Add to your `~/.zshrc` or `~/.bashrc`:
```bash
echo 'export AWS_ACCESS_KEY_ID=your_access_key_id_here' >> ~/.zshrc
echo 'export AWS_SECRET_ACCESS_KEY=your_secret_access_key_here' >> ~/.zshrc
echo 'export AWS_DEFAULT_REGION=ap-south-1' >> ~/.zshrc
source ~/.zshrc
```

**Verify:**
```bash
aws sts get-caller-identity
```

### Method 3: AWS Credentials File (Manual)

Create the credentials file manually:

```bash
# Create .aws directory if it doesn't exist
mkdir -p ~/.aws

# Create credentials file
cat > ~/.aws/credentials << EOF
[default]
aws_access_key_id = YOUR_ACCESS_KEY_ID
aws_secret_access_key = YOUR_SECRET_ACCESS_KEY
EOF

# Create config file
cat > ~/.aws/config << EOF
[default]
region = ap-south-1
output = json
EOF

# Set proper permissions (important for security)
chmod 600 ~/.aws/credentials
chmod 600 ~/.aws/config
```

### Method 4: Named Profiles

If you need multiple AWS accounts:

```bash
aws configure --profile myprofile
```

Then use it with Terraform by setting:
```bash
export AWS_PROFILE=myprofile
```

Or in your `~/.aws/config`:
```ini
[profile myprofile]
aws_access_key_id = YOUR_ACCESS_KEY_ID
aws_secret_access_key = YOUR_SECRET_ACCESS_KEY
region = ap-south-1
```

## Step 3: Verify Configuration

Test that your credentials work:

```bash
# Test AWS CLI access
aws sts get-caller-identity

# List EC2 instances (should work even if empty)
aws ec2 describe-instances --region ap-south-1

# Test Terraform can access AWS
cd terraform
terraform init
terraform plan
```

## Step 4: Security Best Practices

### ✅ DO:
- Use IAM users with least privilege (only necessary permissions)
- Rotate access keys regularly (every 90 days)
- Use different credentials for different environments (dev, staging, prod)
- Never commit credentials to version control
- Use IAM roles when running on EC2 instances

### ❌ DON'T:
- Don't use root account credentials
- Don't share access keys
- Don't commit `.aws/credentials` or `.aws/config` to git
- Don't hardcode credentials in code
- Don't use overly permissive policies (like `AdministratorAccess`)

## Troubleshooting

### Error: "Unable to locate credentials"

**Solution:**
- Verify credentials are set: `aws configure list`
- Check if `~/.aws/credentials` exists and has correct format
- Ensure environment variables are set if using that method

### Error: "Access Denied" or "UnauthorizedOperation"

**Solution:**
- Verify IAM user has necessary permissions (EC2, VPC)
- Check if access keys are correct
- Ensure you're using the right AWS account

### Error: "InvalidClientTokenId"

**Solution:**
- Access Key ID is incorrect
- Recreate access keys in IAM console

### Error: "SignatureDoesNotMatch"

**Solution:**
- Secret Access Key is incorrect
- Recreate access keys in IAM console

### Verify Current Configuration

```bash
# Check current AWS identity
aws sts get-caller-identity

# List current configuration
aws configure list

# Test EC2 access
aws ec2 describe-regions
```

## Quick Reference

| Method | File Location | When to Use |
|--------|--------------|-------------|
| AWS CLI (`aws configure`) | `~/.aws/credentials` | Most common, recommended |
| Environment Variables | Shell session | CI/CD, temporary access |
| Manual credentials file | `~/.aws/credentials` | Advanced users |
| Named Profiles | `~/.aws/config` | Multiple AWS accounts |

## Next Steps

Once credentials are configured:

1. **Create EC2 Key Pair:**
   ```bash
   aws ec2 create-key-pair --region ap-south-1 --key-name flask-app-key --query 'KeyMaterial' --output text > flask-app-key.pem
   chmod 400 flask-app-key.pem
   ```

2. **Deploy Infrastructure:**
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply
   ```

## Additional Resources

- [AWS IAM Documentation](https://docs.aws.amazon.com/iam/)
- [AWS CLI Configuration](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

