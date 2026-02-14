# Security Review - Health Check API

## Overview
This document outlines the security features and best practices implemented in the Health Check API infrastructure.

## Security Requirements Checklist

### 1. IAM Permissions - No Wildcards
**Status: COMPLIANT**

- Lambda execution role uses specific resource ARNs:
  - CloudWatch Logs: `arn:aws:logs:{region}:{account}:log-group:/aws/lambda/{function_name}`
  - DynamoDB: `arn:aws:dynamodb:{region}:{account}:table/{table_name}`
- VPC permissions specify exact subnet and security group ARNs
- Deployment role scoped to specific Lambda function and S3 bucket
- No `*` wildcards except where AWS services mandate it

**Location:** `/modules/iam/main.tf`

### 2. Encryption Everywhere
**Status: COMPLIANT**

#### DynamoDB Server-Side Encryption (SSE)
- Enabled with customer managed KMS key
- Point-in-time recovery enabled
- **Location:** `/modules/dynamodb/main.tf`

#### KMS Customer Managed Key (CMK)
- Automatic key rotation enabled
- Separate keys per environment
- 30-day deletion window for recovery
- **Location:** `/modules/kms/main.tf`

#### Lambda Environment Variables
- Can be encrypted with KMS (optional)
- IAM role includes KMS decrypt permissions
- **Location:** `/modules/lambda/main.tf`

### 3. Lambda in VPC (Bonus)
**Status: IMPLEMENTED**

- Lambda deployed in private subnets
- No internet gateway (cost optimization)
- VPC endpoint for DynamoDB (Gateway endpoint - no cost)
- Security group allows only HTTPS egress
- **Location:** `/modules/vpc/main.tf`

### 4. API Gateway Validation (Bonus)
**Status: IMPLEMENTED**

- Request validation enabled
- Lambda-level validation for required "payload" key
- Proper error responses (400 Bad Request)
- **Location:** `/modules/api_gateway/main.tf`, `/lambda/health_check.py`

### 5. API Key Authentication (Bonus)
**Status: IMPLEMENTED (Configurable)**

- API key authorizer configured
- Can be enabled per environment
- Disabled in staging, enabled in prod by default
- **Location:** `/modules/api_gateway/main.tf`

### 6. DDoS Prevention
**Status: COMPLIANT**

- API Gateway throttling configured:
  - Staging: 100 burst, 50 requests/sec
  - Production: 200 burst, 100 requests/sec
- Configurable per environment
- **Location:** `/modules/api_gateway/main.tf`

### 7. Least Privilege IAM
**Status: COMPLIANT**

All IAM roles follow least privilege:

#### Lambda Execution Role
- CloudWatch: CreateLogGroup, CreateLogStream, PutLogEvents (specific log group)
- DynamoDB: PutItem, UpdateItem (specific table)
- VPC: Network interface operations (specific resources)
- KMS: Decrypt, DescribeKey (specific key)

#### Deployment Role
- Lambda: Update function, publish version (specific function)
- S3: GetObject, PutObject (specific bucket)
- OIDC authentication for GitHub Actions

**Location:** `/modules/iam/main.tf`

## CI/CD Security

### 1. Dependency Scanning
**Status: IMPLEMENTED**

- Safety scan for Python dependencies
- Bandit security scan for Lambda code
- Runs on every push/deployment
- **Location:** `.github/workflows/deploy.yml`

### 2. IaC Security Scanning
**Status: IMPLEMENTED**

- tfsec scan for Terraform misconfigurations
- Checkov scan for compliance checks
- Runs before `terraform apply`
- **Location:** `.github/workflows/deploy.yml`

### 3. Manual Approval for Production
**Status: IMPLEMENTED**

- GitHub Environment protection rules
- Requires manual approval before prod deployment
- Deployment URL visible in GitHub UI
- **Location:** `.github/workflows/deploy.yml`

### 4. AWS OIDC Authentication
**Status: IMPLEMENTED**

- No hardcoded AWS credentials
- Short-lived tokens via GitHub OIDC
- Separate roles for staging and prod
- **Location:** `/modules/iam/main.tf`, `.github/workflows/deploy.yml`

## Network Security

### VPC Configuration
- Private subnets only (no public subnets)
- No NAT Gateway (cost optimization)
- VPC endpoint for DynamoDB (Gateway endpoint)
- Security group allows only HTTPS egress to AWS services

### API Gateway
- HTTPS only (enforced by AWS)
- CORS configured with allowed origins
- Access logs to CloudWatch
- Throttling for rate limiting

## Logging and Monitoring

### CloudWatch Logs
- Lambda function logs with configurable retention (7 days staging, 30 days prod)
- API Gateway access logs with request details
- All logs encrypted at rest by default

### AWS X-Ray (Optional)
- Enabled in production environment
- Disabled in staging to reduce costs
- Traces Lambda execution and API Gateway requests

## Data Protection

### DynamoDB
- Server-side encryption with KMS CMK
- Point-in-time recovery enabled
- Global Secondary Index for timestamp queries
- No public access

### S3 (State Storage)
- Backend configuration uses encryption
- Versioning enabled
- DynamoDB table for state locking

## Recommendations

### Implemented Best Practices
1. Multi-environment separation (staging/prod)
2. Infrastructure as Code with Terraform modules
3. Automated security scanning
4. No hardcoded credentials
5. Encryption at rest and in transit
6. Least privilege IAM policies
7. Network isolation with VPC
8. API throttling and validation
9. Comprehensive logging

### Optional Enhancements
1. AWS WAF for additional API protection
2. AWS Shield Standard (enabled by default, Advanced optional)
3. CloudTrail for audit logging
4. AWS Config for compliance tracking
5. Secrets Manager for API keys
6. Lambda reserved concurrency for cost control

## Compliance

This infrastructure follows:
- AWS Well-Architected Framework - Security Pillar
- AWS Security Best Practices
- OWASP API Security Top 10
- Principle of Least Privilege
- Defense in Depth

## Cost Optimization Notes

- PAY_PER_REQUEST billing for DynamoDB (no idle costs)
- No NAT Gateway (VPC endpoints used instead)
- Gateway VPC endpoint for DynamoDB (no cost)
- Minimal Lambda memory (128MB staging, 256MB prod)
- Short CloudWatch retention (7 days staging)
- X-Ray disabled in staging

## Audit Trail

All infrastructure changes are:
- Version controlled in Git
- Reviewed via Pull Requests
- Deployed through CI/CD pipeline
- Logged in CloudWatch
- Tracked with Terraform state
