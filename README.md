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


Secrets, state files, private keys and `terraform.tfvars` are kept out of version control. Credentials are injected at runtime through Kubernetes Secrets and GitHub encrypted secrets. Instances enforce IMDSv2 and use encrypted storage.
System design and rationale
 How it is built

Terraform provisions a VPC with two public and two private subnets across two Availability Zones, an internet gateway, two route tables, security groups, IAM, an Application Load Balancer, ECR and S3.
three EC2 instances form a k3s cluster: one server (control plane) and two agents (workers).
- **GitHub Actions** builds the Docker image, pushes it to ECR and deploys it to the cluster with `kubectl`.
- **MongoDB Atlas** stores application data outside the cluster.
- Traffic path: Browser, ALB (port 80), worker NodePort 30080, Kubernetes Service, Flask pod (port 5000), MongoDB Atlas.

# Why it was designed this way

| Decision | Reason |
| **Terraform with one module per resource group** | Infrastructure is repeatable, reviewable and easy to destroy. Modules keep each concern separate, and the root only wires them together. |
| **Two Availability Zones** | The ALB requires two, and it keeps the app available if one zone fails. |
| **Public and private subnets, with two route tables** | Public subnets route to the internet gateway, and private subnets are isolated. This is the standard layout for separating internet-facing and internal resources. |
| **Nodes in public subnets, no NAT gateway** | A NAT gateway bills hourly and was too costly for a dev environment. Nodes need internet access to install k3s, so they sit in public subnets. Security groups still limit inbound traffic to the load balancer and the control plane. |
| **Self-managed k3s instead of EKS** | Lighter and cheaper, and it shows how a cluster is assembled. It uses the same Kubernetes API as any other cluster. |
| **One master and two workers** | The control plane and the workloads are separate roles. Two workers give load balancing, self-healing and zero-downtime rolling updates. |
| **ALB forwarding to NodePort 30080** | There is no cloud controller on a self-managed cluster, so a Service cannot create a load balancer. Terraform creates the ALB, and a fixed NodePort connects it to the pods. |
| **Security groups that reference each other** | Workers accept traffic only from the ALB and the control plane, so no worker port is open to the internet. |
| **MongoDB Atlas instead of DocumentDB** | DocumentDB was blocked on the AWS Free plan. Atlas needed no change to the app beyond the connection string. |
| **HTTP only, no ACM, Route 53 or WAF** | These need a registered domain, which this dev environment doesn't have. They can be added later without changing the rest of the design. |
| **Kubernetes Secrets and ConfigMap** | Credentials and settings stay out of the image and the repository. |
| **ECR with a refreshed pull secret** | ECR tokens expire every 12 hours, so the pipeline recreates the secret on every deploy. |
| **GitHub Actions for CI/CD** | Every push to `main` builds, publishes and deploys with no manual steps. |
| **`t3.small` instances** | `t3.micro` ran the control plane out of memory, so the nodes were resized. |

### Trade-offs accepted

- The control plane is a single node, so the cluster is not highly available.
- Traffic is served over HTTP only.
- The control plane's public IP changes if the instance is stopped and restarted.
