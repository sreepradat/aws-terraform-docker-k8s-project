# Cloud Infrastructure Automation with Terraform, Docker & Kubernetes on AWS

A self-directed DevOps project demonstrating end-to-end Infrastructure-as-Code: provisioning AWS infrastructure with Terraform, containerizing an application with Docker, and deploying it to a self-managed Kubernetes (k3s) cluster — all version-controlled and reproducible from code.

## Architecture

```
GitHub Repo (Terraform + App Code)
        │
        ▼
   terraform apply
        │
        ▼
┌─────────────────────────────────────────┐
│              AWS (ap-south-1)            │
│                                           │
│   VPC (10.0.0.0/16)                      │
│   └── Public Subnet (10.0.1.0/24)        │
│        └── EC2 (t3.micro, Ubuntu 22.04)  │
│             ├── Docker                   │
│             └── k3s (Kubernetes)         │
│                  ├── Deployment (2 pods) │
│                  └── Service (NodePort)  │
│                                           │
│   S3 (Terraform remote state)            │
│   DynamoDB (state locking)               │
└─────────────────────────────────────────┘
        │
        ▼
  Docker Hub (container image registry)
```

## What this project does

1. Provisions a complete AWS network from scratch — VPC, public subnet, internet gateway, route table, and security group — using Terraform.
2. Provisions an EC2 instance into that network, with SSH access via a Terraform-managed key pair.
3. Installs Docker and k3s (a lightweight, certified Kubernetes distribution) on that instance.
4. Containerizes a small Flask web application and pushes the image to Docker Hub.
5. Deploys the application to the k3s cluster as a Kubernetes **Deployment** (2 replicas) and exposes it via a **Service** (NodePort), demonstrating self-healing and load-balancing across pods.
6. Stores Terraform state remotely in S3 (versioned) with DynamoDB-based state locking, instead of keeping state locally.

## Key architecture decisions

**Why k3s instead of AWS EKS?**
EKS's managed control plane costs ~$0.10/hour (~$73/month) regardless of usage, which isn't covered by AWS's free tier. k3s is a genuine, CNCF-certified Kubernetes distribution — same `kubectl` interface and core concepts — that runs on a single free-tier EC2 instance at zero infrastructure cost, making it a practical choice for a self-funded learning project without sacrificing the legitimacy of the Kubernetes experience.

**Why remote Terraform state (S3 + DynamoDB) instead of local state?**
Local state (`terraform.tfstate` on a single machine) is a single point of failure — if the file is lost, Terraform loses track of everything it manages. Storing state in a versioned S3 bucket protects against data loss and enables rollback. DynamoDB provides state locking, preventing concurrent `terraform apply` operations from corrupting the state — essential for any team environment.

**Why t3.micro over t2.micro?**
AWS's Free Tier structure changed in July 2025 for new accounts, moving to a credit-based model with a different set of free-tier-eligible instance types. `t3.micro` is the eligible burstable-performance instance type for this account/region combination.

## Tech stack

- **IaC:** Terraform (AWS provider)
- **Cloud:** AWS (VPC, EC2, S3, DynamoDB)
- **Containers:** Docker
- **Orchestration:** Kubernetes (k3s)
- **App:** Python (Flask)
- **CI/CD (planned next):** GitHub Actions

## Repository structure

```
.
├── main.tf              # Terraform + AWS provider config, S3 demo bucket
├── network.tf            # VPC, subnet, IGW, route table, security group
├── compute.tf             # EC2 instance, SSH key pair, AMI lookup
├── backend-setup.tf        # S3 bucket + DynamoDB table for remote state
├── backend.tf                # Remote state backend configuration
├── app/
│   ├── app.py                  # Flask application
│   ├── Dockerfile                # Container image definition
│   └── requirements.txt            # Python dependencies
└── k8s/
    ├── deployment.yaml              # Kubernetes Deployment (2 replicas)
    └── service.yaml                   # Kubernetes Service (NodePort)
```

## How to reproduce

1. Clone this repo and configure AWS CLI credentials (`aws configure`)
2. `terraform init`
3. `terraform apply`
4. SSH into the created EC2 instance, install Docker and k3s (see architecture notes above)
5. Build and push the Docker image: `docker build -t <your-dockerhub>/k8s-sample-app:v1 ./app`
6. Apply the Kubernetes manifests: `kubectl apply -f k8s/`
7. Access the app at `http://<ec2-public-ip>:30080`

## Next steps

- Refactor into reusable Terraform modules
- Add a GitHub Actions CI/CD pipeline to automate `plan`/`apply` on push
- Add HTTPS via a reverse proxy / Ingress controller

---

Built by [Sai Sreeprada Tummalapalli](https://github.com/sreepradat) as a hands-on project to build production-relevant DevOps skills.