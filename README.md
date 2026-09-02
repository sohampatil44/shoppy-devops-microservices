Enterprise E-Commerce Platform

Production-grade cloud-native e-commerce platform built with microservices, Kubernetes, AWS, and modern DevOps practices.

Architecture
                    Internet
                       |
                   CloudFront
                       |
                      ALB
                       |
                     EKS
                       |
        +--------------+--------------+
        |              |              |
   Auth Service   Product Service   Order Service
        |              |              |
        +--------------+--------------+
                       |
                  Aurora MySQL

              Kafka / SQS
                   |
                  KEDA
                   |
             Event-driven
              Autoscaling
Technology Stack
Cloud & Infrastructure
AWS
EKS
EC2
VPC
Public & Private Subnets
Aurora MySQL
S3
SQS
ECR
CloudFront
Application Load Balancer
Kubernetes
Kubernetes
Helm
AWS Load Balancer Controller
KEDA
ArgoCD
Argo Rollouts
CI/CD
GitHub Actions
Docker
ECR
ArgoCD GitOps
Canary Deployments
Automated Rollbacks
Observability
Prometheus
Grafana
CloudWatch
Security
IAM
IRSA
AWS Secrets Manager / SSM Parameter Store
Kubernetes Secrets
Microservices
Auth Service
Product Service
Order Service
Payment Service
Inventory Service
Notification Service
Scaling

The platform uses multiple levels of scaling:

HPA — CPU/memory-based Pod autoscaling
KEDA — event-driven autoscaling using Kafka/SQS
Karpenter / Cluster Autoscaler — worker-node autoscaling
Argo Rollouts — controlled canary deployments
Current Status

🚧 Under Development

Infrastructure and application components are being implemented incrementally.

Planned Architecture

The final platform will demonstrate:

Infrastructure as Code with Terraform
Production-grade AWS EKS
Microservices architecture
Event-driven communication
Managed relational database with Aurora
Secure AWS authentication using IRSA
GitOps with ArgoCD
Canary deployments with Argo Rollouts
Event-driven autoscaling with KEDA
CI/CD with GitHub Actions
Monitoring and observability with Prometheus/Grafana
Automated rollback and failure recovery

Project: Enterprise Cloud-Native E-Commerce Platform
Status: In Development