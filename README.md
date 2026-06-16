AWS Infrastructure with Terraform
Infrastructure as Code (IaC) project that provisions a full AWS environment for my DevOps portfolio site using Terraform, with separate dev and prod workspaces.

---

## Tech Stack

- **Terraform** — Infrastructure as Code
- **AWS EC2** — Hosts the Dockerized portfolio app
- **AWS VPC** — Custom network with subnet, IGW, and route tables
- **AWS S3** — Stores build artifacts with versioning enabled
- **Docker + Nginx** — Serves the React portfolio app
- **AWS CLI** — Used for authentication and credential management

---

## Project Structure
mariam-portfolio-infra/

├── provider.tf       # AWS provider and Terraform version config

├── variables.tf      # Input variables (region, key pair)

├── main.tf           # Core infrastructure resources

└── outputs.tf        # Output values (EC2 IP, S3 bucket, environment)

---

## Infrastructure Overview

Each workspace provisions the following resources independently:

| Resource | Description |
|---|---|
| VPC | Isolated network per environment |
| Public Subnet | With auto-assigned public IPs |
| Internet Gateway | Allows public internet access |
| Route Table | Routes traffic through the IGW |
| Security Group | Opens ports 22 (SSH) and 8080 (app) |
| EC2 Instance | Runs the Dockerized React/Nginx app |
| S3 Bucket | Stores assets with versioning enabled |

---

## Environment Separation

Uses Terraform workspaces to maintain completely isolated dev and prod environments:

| Setting | Dev | Prod |
|---|---|---|
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| EC2 Type | `t3.micro` | `t3.small` |
| S3 Bucket | `dev-mariam-portfolio-assets` | `prod-mariam-portfolio-assets` |

---

## How to Deploy

### Prerequisites
- Terraform installed
- AWS CLI configured (`aws configure`)
- EC2 Key Pair created in AWS Console

### Deploy Dev
```bash
terraform init
terraform workspace new dev
terraform workspace select dev
terraform apply -var="key_pair_name=your-key-name"
```

### Deploy Prod
```bash
terraform workspace new prod
terraform workspace select prod
terraform apply -var="key_pair_name=your-key-name"
```

### Destroy (to avoid AWS charges)
```bash
terraform workspace select dev
terraform destroy -var="key_pair_name=your-key-name"

terraform workspace select prod
terraform destroy -var="key_pair_name=your-key-name"
```

---

## Security Notes

- IAM user with scoped credentials used (never root account)
- `.terraform/` and state files excluded via `.gitignore`
- Key pair `.pem` file stored locally, never committed to Git
- Security group restricts access to ports 22 and 8080 only

---

## Author

**Mariam Ayman**  
CS Student — Cairo University  
DevOps Engineering Track  
[GitHub](https://github.com/maryoussef149-cell) • [Portfolio](https://mariam-portfolio-khaki.vercel.app)
