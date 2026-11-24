# Scalable E-commerce Platform - K3s IaC
# Scalable E-commerce Platform on k3s (Infrastructure as Code)

A containerized Flask e-commerce app running on a self-managed Kubernetes (k3s) cluster on AWS. Infrastructure is defined with Terraform, and every push to `main` is built, published and deployed automatically with GitHub Actions.

## What it does

- **Terraform** provisions the AWS infrastructure through modules: VPC and subnets across two Availability Zones, EC2 nodes, an Application Load Balancer, security groups, IAM roles, ECR, S3, Secrets Manager, and CloudWatch alarms with SNS notifications.
- **k3s (Kubernetes)** orchestrates the containers on one control plane node and two worker nodes.
- **GitHub Actions** builds the Docker image, pushes it to Amazon ECR and rolls it out to the cluster.
- **MongoDB Atlas** stores the application data.

## Scalability and resilience

- Scale the app by changing the replica count, and the cluster by changing `worker_count` in Terraform.
- The load balancer spreads traffic across workers, and the Kubernetes Service spreads it across healthy pods.
- Kubernetes restarts failed containers and reschedules pods when a node fails.
- Rolling updates replace pods gradually, so releases cause no downtime.

## Tech stack

Terraform, AWS (VPC, EC2, ALB, ECR, S3, IAM, Secrets Manager, CloudWatch, SNS), k3s, Docker, Python, Flask, Gunicorn, MongoDB Atlas, GitHub Actions.

## Project structure

```
.github/workflows/    CI/CD pipeline
backend/              Flask app and Dockerfile
k8s/                  Kubernetes manifests
environments/dev/     Terraform root configuration
modules/              vpc, security, ec2, alb, storage, dns-monitoring
```

## Getting started

1. From `environments/dev`, run `terraform init` and `terraform apply`, with variables in a local `terraform.tfvars` file.
2. Install the k3s server on the control plane instance and join the workers with the node token.
3. Create the app and registry pull secrets with `kubectl create secret`.
4. Deploy with `kubectl apply -f k8s/`, or push to `main` and let the pipeline do it.
5. Open the address from `terraform output alb_dns_name`.

Run `terraform destroy` when finished to avoid charges.

## Security

Secrets, state files, private keys and `terraform.tfvars` are kept out of version control. Credentials are injected at runtime through Kubernetes Secrets and GitHub encrypted secrets. Instances enforce IMDSv2 and use encrypted storage.
