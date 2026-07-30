# DevOps Assignment - Real-Time WebSocket Application

## Project Overview
This project involves debugging, deploying, and automating a containerized real-time WebSocket application using Docker, Nginx, and an automated CI/CD pipeline on AWS.

## Architecture
- **AWS EC2 (t2.micro)**: Hosts the containerized application.
- **Docker Compose**: Manages the multi-container setup (Backend and Nginx).
- **Nginx**: Acts as a reverse proxy, serving frontend static files and upgrading HTTP connections to WebSockets for the backend.
- **Application Load Balancer (ALB)**: A production-grade load balancer that accepts internet traffic and routes it to the EC2 instances in the Auto Scaling Group.

## Docker & Networking Setup
The application uses Docker Compose with two main services:
1. **Backend**: Runs a FastAPI application on port `8000`.
2. **Nginx**: Maps port `80` on the host to port `80` inside the container. It communicates with the backend over Docker's internal network using the service name `backend`.

## Issues Identified & Fixed
1. **Dockerfile (Host Binding)**: The backend was binding to `127.0.0.1`, making it unreachable from Nginx. Fixed by binding to `0.0.0.0`.
2. **docker-compose.yml (Volume Mapping)**: The frontend directory was not mounted to the Nginx container, resulting in a 404 error for the UI. Fixed by uncommenting the volume mount.
3. **nginx.conf (Proxy Pass)**: Nginx was trying to proxy to `localhost`, which refers to the Nginx container itself. Fixed by proxying to the `backend` Docker service name.
4. **nginx.conf (WebSockets)**: The `Upgrade` and `Connection` headers were commented out, breaking the WebSocket handshake. Fixed by enabling these headers.

## CI/CD Pipeline
Deployment is fully automated using **GitHub Actions**. 
On every push to the `main` branch, the pipeline:
1. Connects to the AWS EC2 instance via SSH.
2. Pulls the latest code from the repository.
3. Runs `docker-compose up -d --build` to rebuild and restart the containers seamlessly.

## Infrastructure as Code (Bonus)
The infrastructure is provisioned using Terraform, featuring:
- A custom VPC with public subnets across two Availability Zones.
- A production-grade Security Group setup where the EC2 instance only accepts web traffic from the ALB.
- An Auto Scaling Group (ASG) maintaining the desired capacity, attached to an Application Load Balancer.
