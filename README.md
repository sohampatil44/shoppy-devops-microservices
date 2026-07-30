# DevOps Assignment - Real-Time WebSocket Application

**Live Application URL:** [https://devops-assignment-alb-967533595.us-east-1.elb.amazonaws.com](https://devops-assignment-alb-967533595.us-east-1.elb.amazonaws.com)

## Project Overview
This project involves debugging, deploying, and automating a containerized real-time WebSocket application using Docker, Nginx, and an automated CI/CD pipeline on AWS. The infrastructure is entirely provisioned using Terraform.

---

## Architecture Diagram

```mermaid
graph TD
    Client([User Browser]) -->|HTTPS:443 / WSS:443| ALB[AWS Application Load Balancer]
    
    subgraph AWS Cloud
        ALB -->|HTTP:80 / WS:80| EC2[EC2 Instance t2.micro]
        
        subgraph Auto Scaling Group
            subgraph Docker Environment
                EC2 -->|Port 80| NGINX[Nginx Reverse Proxy]
                NGINX -->|Frontend| StaticFiles[Static HTML/JS]
                NGINX -->|Proxy Pass: 8000| Backend[FastAPI Backend]
            end
        end
    end
    
    GithubActions([GitHub Actions CI/CD]) -.->|SSH / docker-compose up| EC2
```

---

## Docker & Networking Setup
The application uses Docker Compose with two main services isolated within a custom Docker bridge network:
1. **Backend**: Runs a FastAPI application exposed internally on port `8000`.
2. **Nginx**: Maps port `80` on the host EC2 instance to port `80` inside the Nginx container. Nginx communicates with the backend over Docker's internal DNS using the service name `backend`.

### Reverse Proxy & WebSockets (Nginx)
Nginx is configured to act as a reverse proxy that:
- Serves the frontend static files directly from the mounted `/usr/share/nginx/html` directory.
- Routes any traffic hitting the `/ws` endpoint to the FastAPI backend container (`http://backend:8000/ws`).
- Explicitly handles WebSocket upgrade headers (`Upgrade: websocket` and `Connection: Upgrade`) to ensure the HTTP connection successfully upgrades to a persistent WebSocket connection.

---

## Infrastructure Configuration & Explanations

### Load Balancer Architecture
The architecture utilizes an **AWS Application Load Balancer (ALB)** spanning across two public subnets in different Availability Zones (for high availability). The ALB acts as the primary ingress point and is configured with an HTTPS listener (port 443) using a self-signed TLS certificate to securely encrypt traffic. It forwards this traffic to a Target Group on port 80. Security Groups are configured so that the EC2 instances *only* accept web traffic originating from the ALB, providing an isolated and secure production-grade boundary.

### Auto-Scaling Approach
An **Auto Scaling Group (ASG)** is attached to the ALB's Target Group. The ASG uses a Launch Template configured with an Ubuntu AMI and the necessary Security Groups. It is currently set to maintain a desired capacity of `1` instance (to stay within the AWS Free Tier), but it ensures that if the EC2 instance crashes, becomes unresponsive, or fails the ALB health checks, a new healthy instance will automatically be spun up to replace it without human intervention.

---

## CI/CD Pipeline
Deployment is fully automated using **GitHub Actions**. 
On every push to the `main` branch, the pipeline:
1. Connects to the AWS EC2 instance dynamically via SSH.
2. Pulls the latest code from the repository.
3. Runs `sudo docker-compose up -d --build` to rebuild and restart the containers seamlessly.

---

## Steps to Deploy

If you wish to deploy this infrastructure from scratch, follow these steps:

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yaswanthsai257/devops.git
   cd devops
   ```
2. **Provision the Infrastructure via Terraform**:
   Ensure you have AWS credentials configured locally.
   ```bash
   terraform init
   terraform apply -auto-approve
   ```
3. **Configure GitHub Secrets**:
   The CI/CD pipeline requires the following repository secrets to run:
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`
   - `SSH_PRIVATE_KEY` (The private key corresponding to the EC2 keypair)
4. **Trigger Deployment**:
   Make a commit and push to the `main` branch. The GitHub Action will automatically SSH into the provisioned EC2 instance, pull the code, and launch the Docker containers.
5. **Access the Application**:
   Navigate to the ALB DNS URL outputted by Terraform in your browser.

---

## Issues Identified & Fixed in Provided Code
1. **Dockerfile (Host Binding)**: The backend was binding to `127.0.0.1`, making it unreachable from Nginx. Fixed by binding to `0.0.0.0`.
2. **docker-compose.yml (Volume Mapping)**: The frontend directory was not mounted to the Nginx container, resulting in a 404 error for the UI. Fixed by uncommenting the volume mount.
3. **nginx.conf (Proxy Pass)**: Nginx was trying to proxy to `localhost`, which refers to the Nginx container itself. Fixed by proxying to the `backend` Docker service name.
4. **nginx.conf (WebSockets)**: The `Upgrade` and `Connection` headers were commented out, breaking the WebSocket handshake. Fixed by enabling these headers.
