# CleverTap Infrastructure — Terraform

Production-grade AWS infrastructure for a containerized application platform.

## Components

| Component | Resource | Purpose |
|-----------|----------|---------|
| **VPC** | `aws_vpc`, subnets, NAT, IGW | Network isolation with public/private tiers |
| **EKS** | `aws_eks_cluster` (Auto Mode) | Managed Kubernetes with dynamic node provisioning via Karpenter |
| **IAM** | Roles, OIDC, IRSA policies | Least-privilege access for all components |
| **DynamoDB** | Table + GSI + auto-scaling | Serverless NoSQL with PITR and TTL |
| **ALB** | `aws_lb`, target groups, listeners | Layer-7 load balancing with HTTP→HTTPS redirect |
| **Security** | Security groups, KMS, flow logs | Defense-in-depth network and encryption controls |

## File Structure

```
terraform/
├── main.tf                   # Providers, backend, data sources
├── variables.tf              # All input variables with validation
├── outputs.tf                # Infrastructure outputs
├── vpc.tf                    # VPC, subnets, NAT, route tables, flow logs
├── security-groups.tf        # ALB and EKS cluster security groups
├── iam.tf                    # IAM roles, OIDC, IRSA policies, KMS
├── eks.tf                    # EKS cluster configured with Auto Mode
├── dynamodb.tf               # DynamoDB table, GSI, auto-scaling
├── alb.tf                    # ALB, target group, HTTP/HTTPS listeners
├── terraform.tfvars.example  # Example variable values
└── README.md                 # This file
```

## Quick Start

```bash
# 1. Initialize Terraform
cd terraform
terraform init

# 2. Create your variable file
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 3. Preview changes
terraform plan

# 4. Apply infrastructure
terraform apply

# 5. Configure kubectl
aws eks update-kubeconfig \
  --name clevertap-production-eks \
  --region ap-south-1
```

## Security Features

- **Least-Privilege IAM**: Every role has only the permissions it needs
- **IRSA (IAM Roles for Service Accounts)**: Pods assume fine-grained roles via OIDC
- **KMS Encryption**: EKS secrets encrypted at rest with auto-rotating keys
- **VPC Flow Logs**: All network traffic logged to CloudWatch
- **Private Subnets**: EKS nodes have no public IP addresses
- **Security Groups**: Granular ingress/egress rules per tier
- **TLS 1.3**: ALB HTTPS listener uses `ELBSecurityPolicy-TLS13-1-2-2021-06`
- **DynamoDB SSE**: Server-side encryption enabled by default
- **PITR**: Point-in-time recovery for DynamoDB disaster recovery

## Auto-Scaling

### EKS Nodes (Auto Mode)
- Nodes are fully managed by AWS using Karpenter
- Dynamic provisioning based on application requirements
- No need to configure or manage scaling groups manually

### DynamoDB (Application Auto Scaling)
- Available when `dynamodb_billing_mode = "PROVISIONED"`
- Target tracking at 70% utilization for both read/write
- Scales both the base table and GSI independently

## Cost Optimization Tips

| Setting | Dev/Staging | Production |
|---------|-------------|------------|
| `single_nat_gateway` | `true` | `false` |
| `dynamodb_billing_mode` | `"PAY_PER_REQUEST"` | `"PROVISIONED"` |
| `az_count` | `2` | `3` |

## Outputs Reference

After `terraform apply`, key outputs include:

```bash
# Get all outputs
terraform output

# Specific values
terraform output eks_cluster_endpoint
terraform output alb_dns_name
terraform output dynamodb_table_name
terraform output eks_kubeconfig_command
```
