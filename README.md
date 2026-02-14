# Serverless Health Check API with CI/CD

A production-ready serverless health check API built with AWS Lambda, API Gateway, and DynamoDB, fully automated with Terraform and GitHub Actions CI/CD pipeline.

## Table of Contents

- [Architecture](#architecture)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Deployment](#deployment)
- [API Usage](#api-usage)
- [Security](#security)
- [CI/CD Pipeline](#cicd-pipeline)
- [Troubleshooting](#troubleshooting)

## Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────┐
│       API Gateway (HTTP API)        │
│  - Throttling (DDoS Prevention)     │
│  - Request Validation                │
│  - Access Logging                    │
└──────────────┬──────────────────────┘
               │
               ▼
        ┌──────────────┐
        │   VPC        │
        │  ┌────────┐  │
        │  │ Lambda │  │
        │  └────┬───┘  │
        │       │      │
        └───────┼──────┘
                │
    ┌───────────┴───────────┐
    ▼                       ▼
┌───────────┐         ┌────────────┐
│ DynamoDB  │         │ CloudWatch │
│  (KMS)    │         │   Logs     │
└───────────┘         └────────────┘
```

## Features

### Core Features
- **Infrastructure as Code**: All AWS infrastructure defined with Terraform
- **Multi-Environment**: Separate staging and production environments via `.tfvars` files
- **DynamoDB**: Server-Side Encryption (SSE) with customer managed KMS key
- **API Gateway**: HTTP API with GET/POST endpoints at `/health`
- **Lambda Function**: Python-based health check with request validation
- **IAM**: Least-privilege roles with no wildcard permissions
- **DDoS Prevention**: API Gateway throttling (configurable burst and rate limits)

### Bonus Features Implemented
- **Customer Managed KMS Key**: Encryption with automatic key rotation
- **Lambda in VPC**: Private subnet deployment with VPC endpoints
- **Request Validation**: API Gateway and Lambda-level validation
- **API Key Authentication**: Optional API key auth (enabled in prod)
- **Reusable Terraform Modules**: 6 production-ready modules
- **Lambda Versioning**: Automatic versioning and aliasing
- **Manual Approval**: Production deployment requires manual approval

### CI/CD Features
- **Automated Deployments**: GitHub Actions workflow for staging and prod
- **Security Scanning**:
  - Lambda dependency scanning (Safety, Bandit)
  - IaC security scanning (tfsec, Checkov)
- **Lambda Packaging**: Automatic packaging with dependencies
- **AWS OIDC**: Secure authentication without hardcoded credentials
- **Environment Protection**: Manual approval step for production

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.5.0
3. **AWS CLI** configured with credentials
4. **Python** 3.11+ (for local testing)
5. **GitHub Repository** (for CI/CD)

### AWS Resources to Create Before Deployment

1. **S3 Bucket** for Terraform state (optional but recommended)
2. **DynamoDB Table** for Terraform state locking (optional)
3. **S3 Bucket** for Lambda deployment artifacts
4. **GitHub OIDC Provider** in AWS IAM

## Project Structure

```
.
├── modules/                      # Reusable Terraform modules
│   ├── dynamodb/                # DynamoDB table with SSE
│   ├── lambda/                  # Lambda function
│   ├── api_gateway/             # API Gateway HTTP API
│   ├── iam/                     # IAM roles and policies
│   ├── kms/                     # KMS customer managed key
│   └── vpc/                     # VPC with private subnets
├── environments/                # Environment-specific configurations
│   ├── staging.tfvars          # Staging environment variables
│   └── prod.tfvars             # Production environment variables
├── lambda/                      # Lambda function source code
│   ├── health_check.py         # Main Lambda handler
│   └── requirements.txt        # Python dependencies
├── .github/workflows/           # CI/CD pipeline
│   └── deploy.yml              # GitHub Actions workflow
├── main.tf                      # Root Terraform configuration
├── variables.tf                 # Input variables
├── outputs.tf                   # Output values
├── providers.tf                 # Provider configuration
├── backend.tf                   # Backend configuration
├── README.md                    # This file
└── SECURITY_REVIEW.md          # Security compliance documentation
```

## Quick Start

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd health-check-api
```

### 2. Configure Environment Variables

Update the `.tfvars` files in `environments/` directory:

**environments/staging.tfvars:**
```hcl
github_repo       = "your-org/your-repo"
deployment_bucket = "your-deployment-bucket-staging"
```

**environments/prod.tfvars:**
```hcl
github_repo       = "your-org/your-repo"
deployment_bucket = "your-deployment-bucket-prod"
```

### 3. Configure Terraform Backend (Optional)

Edit `backend.tf` and uncomment the S3 backend configuration:

```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "health-check-api/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

### 4. Local Deployment

```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Plan deployment (staging)
terraform plan -var-file=environments/staging.tfvars

# Apply deployment
terraform apply -var-file=environments/staging.tfvars
```

### 5. Get Outputs

```bash
# Get API endpoint
terraform output health_endpoint_url

# Get all outputs
terraform output
```

## Deployment

### Automated Deployment (CI/CD)

1. **Push to main branch** → Automatic staging deployment
2. **Manual production deployment**:
   - Go to GitHub Actions
   - Select "Deploy Health Check API" workflow
   - Click "Run workflow"
   - Select "prod" environment
   - Approve deployment when prompted

### Manual Deployment

#### Staging Environment
```bash
terraform apply -var-file=environments/staging.tfvars
```

#### Production Environment
```bash
terraform apply -var-file=environments/prod.tfvars
```

## API Usage

### Endpoint URLs

After deployment, retrieve the endpoint URL:
```bash
terraform output health_endpoint_url
```

### GET /health

```bash
curl -X GET https://{api-id}.execute-api.us-east-1.amazonaws.com/health
```

**Response:**
```json
{
  "status": "healthy",
  "message": "Request processed and saved.",
  "request_id": "550e8400-e29b-41d4-a716-446655440000",
  "timestamp": 1707917234
}
```

### POST /health

```bash
curl -X POST https://{api-id}.execute-api.us-east-1.amazonaws.com/health \
  -H "Content-Type: application/json" \
  -d '{"payload": "your data here"}'
```

**Response:**
```json
{
  "status": "healthy",
  "message": "Request processed and saved.",
  "request_id": "550e8400-e29b-41d4-a716-446655440001",
  "timestamp": 1707917235
}
```

### Error Responses

**Missing "payload" key (POST):**
```json
{
  "error": "Bad Request",
  "message": "Request body must contain 'payload' key"
}
```

**Invalid JSON:**
```json
{
  "error": "Bad Request",
  "message": "Invalid JSON in request body"
}
```

## Security

### Key Security Features

1. **No Wildcard IAM Permissions**: All IAM policies use specific resource ARNs
2. **Encryption Everywhere**:
   - DynamoDB with KMS CMK
   - CloudWatch Logs (default encryption)
   - S3 state backend (encrypted)
3. **Lambda in VPC**: Private subnet deployment with no internet access
4. **API Gateway Throttling**: DDoS prevention with configurable limits
5. **Request Validation**: Both API Gateway and Lambda-level validation
6. **Least Privilege**: Minimal IAM permissions for Lambda execution and deployment
7. **OIDC Authentication**: No hardcoded AWS credentials in CI/CD

See [SECURITY_REVIEW.md](SECURITY_REVIEW.md) for detailed security documentation.

### Environment-Specific Security

| Feature | Staging | Production |
|---------|---------|------------|
| API Key Auth | Disabled | Enabled |
| X-Ray Tracing | Disabled | Enabled |
| Log Retention | 7 days | 30 days |
| Lambda Memory | 128 MB | 256 MB |
| Throttle Burst | 100 | 200 |
| Throttle Rate | 50/sec | 100/sec |

## CI/CD Pipeline

### Pipeline Stages

1. **Lambda Security Scan**:
   - Safety scan for dependency vulnerabilities
   - Bandit scan for code security issues

2. **Terraform Security Scan**:
   - tfsec for Terraform misconfigurations
   - Checkov for compliance checks

3. **Lambda Packaging**:
   - Install dependencies
   - Create deployment package
   - Upload as artifact

4. **Deploy to Staging**:
   - Runs on push to main branch
   - Terraform plan and apply
   - Lambda function update
   - Automated health check test

5. **Deploy to Production**:
   - Manual workflow dispatch
   - Manual approval required
   - Terraform plan and apply
   - Lambda function update with versioning
   - Automated health check test
   - Git tag for deployment tracking

### GitHub Secrets Required

Configure these secrets in your GitHub repository:

- `AWS_ACCOUNT_ID`: Your AWS account ID
- `STAGING_DEPLOYMENT_BUCKET`: S3 bucket for staging artifacts
- `PROD_DEPLOYMENT_BUCKET`: S3 bucket for production artifacts

### GitHub Environments

Create two environments with protection rules:

1. **staging**: No special restrictions
2. **prod**: Require manual approval from designated reviewers

## Troubleshooting

### Terraform Issues

**Issue**: `Error: backend configuration changed`
```bash
terraform init -reconfigure
```

**Issue**: State lock timeout
```bash
# Manually release lock from DynamoDB table
aws dynamodb delete-item \
  --table-name terraform-state-lock \
  --key '{"LockID":{"S":"your-lock-id"}}'
```

### Lambda Issues

**Issue**: Lambda timeout in VPC
- Check VPC endpoint configuration
- Verify security group egress rules
- Ensure subnets are in correct AZs

**Issue**: DynamoDB write permission denied
- Verify IAM role has correct table ARN
- Check KMS key permissions if using encryption

### API Gateway Issues

**Issue**: 403 Forbidden
- Check Lambda permissions for API Gateway invocation
- Verify API key if enabled

**Issue**: 429 Too Many Requests
- Adjust throttling limits in `.tfvars` file
- Check CloudWatch metrics for actual usage

### CI/CD Issues

**Issue**: AWS authentication failed
```bash
# Verify OIDC provider configuration
aws iam list-open-id-connect-providers

# Verify role trust policy
aws iam get-role --role-name staging-deployment-role
```

**Issue**: Terraform plan fails
- Check that required variables are set
- Verify S3 backend bucket exists
- Ensure AWS credentials have sufficient permissions

## Monitoring

### CloudWatch Dashboards

View metrics and logs:
- Lambda function metrics: Invocations, errors, duration
- API Gateway metrics: Request count, latency, 4xx/5xx errors
- DynamoDB metrics: Read/write capacity, throttling

### Logs

```bash
# Lambda logs
aws logs tail /aws/lambda/staging-health-check-lambda --follow

# API Gateway logs
aws logs tail /aws/apigateway/staging-health-api --follow
```

### X-Ray Tracing (Production)

```bash
# View service map in AWS Console
# CloudWatch → X-Ray → Service Map
```

## Cost Estimation

### Staging Environment (Low Traffic)
- API Gateway: ~$0.10/month
- Lambda: ~$0.20/month (100k requests)
- DynamoDB: ~$0.25/month (PAY_PER_REQUEST)
- KMS: $1.00/month
- VPC: $0.00 (no NAT Gateway)
- **Total: ~$1.55/month**

### Production Environment (Medium Traffic)
- API Gateway: ~$1.00/month
- Lambda: ~$2.00/month (1M requests)
- DynamoDB: ~$1.25/month (PAY_PER_REQUEST)
- KMS: $1.00/month
- VPC: $0.00 (no NAT Gateway)
- X-Ray: ~$0.50/month
- **Total: ~$5.75/month**

## Contributing

1. Create a feature branch
2. Make changes
3. Run `terraform fmt -recursive`
4. Commit with clear messages
5. Create Pull Request
6. Wait for security scans to pass
7. Request review

## License

This project is licensed under the MIT License.

## Support

For issues and questions:
- Create an issue in GitHub
- Review [SECURITY_REVIEW.md](SECURITY_REVIEW.md) for security questions
- Check CloudWatch logs for runtime errors

## Acknowledgments

- AWS Well-Architected Framework
- Terraform AWS Provider Documentation
- GitHub Actions Documentation
- Python boto3 Documentation
