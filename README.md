# ACME Technologies

Production-ready AWS infrastructure for an **Infrastructure Engineering** internship project.

**Live application:** http://13.232.53.113  
**Region:** `ap-south-1` (Mumbai)  
**GitHub:** https://github.com/hammidbinaejaz/acme-technologies

## Architecture

![ACME AWS Architecture](./architecture/architecture-diagram.png)

## Project Structure

```
acme-technologies/
├── README.md
├── architecture/
│   └── architecture-diagram.png      # Live AWS architecture diagram
├── docs/
│   ├── Deployment Guide.docx
│   ├── Operations Runbook.docx
│   ├── Cost Analysis.docx
│   ├── Security Review.docx
│   └── screenshot-session/             # AWS Console screenshots
├── application/
│   └── app.js                          # Node.js Express application
├── config/
│   └── cloudwatch-agent.json           # CloudWatch Agent configuration
├── scripts/
│   ├── deploy-db.sh                    # Deploy app + MySQL to EC2
│   ├── setup-mysql.sh                  # Full MySQL setup script
│   └── terraform-import.sh             # Import live AWS into Terraform
└── terraform/
    ├── versions.tf
    ├── provider.tf
    ├── variables.tf
    ├── networking.tf
    ├── security.tf
    ├── iam.tf
    ├── ec2.tf
    ├── rds.tf
    ├── s3.tf
    ├── monitoring.tf
    ├── outputs.tf
    └── terraform.tfvars.example
```

## Application Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /` | Landing page |
| `GET /api` | REST API |
| `GET /health` | Health check |
| `GET /db` | MySQL connectivity test |

## Infrastructure Stack

| Layer | Services |
|-------|----------|
| **Compute** | EC2 t3.micro — Amazon Linux 2023, Nginx, Node.js, PM2 |
| **Database** | RDS MySQL 8.4 (private subnet) |
| **Storage** | S3 — assets, uploads, backups |
| **Monitoring** | CloudWatch metrics, alarms, logs |
| **Alerting** | SNS `acme-alerts` |
| **Admin** | AWS Systems Manager Session Manager |
| **IaC** | Terraform (AWS Provider v6+) |

## Quick Start — Terraform

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set db_password
terraform init
../scripts/terraform-import.sh                 # import existing resources
terraform plan
```

See [`terraform/README.md`](./terraform/README.md) for full deployment instructions.

## Security Notes

- EC2 allows **HTTP (80) only** — no SSH ingress
- Admin access via **Session Manager**
- `acme-key.pem` is gitignored — never commit secrets
- RDS in private subnets with encryption enabled

## Future Enhancements

- Amazon CloudFront (CDN)
- Amazon Route 53 (DNS)
- HTTPS with ACM certificate
