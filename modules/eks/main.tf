module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = "1.30"

  # EKS Cluster Endpoint Access
  # In true production, public_access is usually false and accessed via VPN.
  # For learning/development, we keep it true so you can use kubectl from your laptop.
  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true

  vpc_id                   = var.vpc_id
  subnet_ids               = var.private_subnets
  control_plane_subnet_ids = var.private_subnets

  # IRSA (IAM Roles for Service Accounts)
  # This is critical for granting Pods access to AWS services like S3 or SQS securely.
  enable_irsa = true

  # Managed Node Groups
  # This replaces your old ASG and user_data.sh. AWS provides the Golden AMIs automatically.
  eks_managed_node_group_defaults = {
    ami_type       = "AL2_x86_64"
    instance_types = ["t3.large"]
    
    # We are attaching policies needed for Karpenter and AWS Load Balancer Controller later
    iam_role_additional_policies = {
      AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    }
  }

  eks_managed_node_groups = {
    # The primary node group. 
    # Karpenter will run here, and then Karpenter will provision additional nodes as needed by KEDA.
    core_node_group = {
      min_size     = 1
      max_size     = 3
      desired_size = 2

      instance_types = ["t3.large"]
      capacity_type  = "ON_DEMAND"

      labels = {
        role = "core"
      }
    }
  }

  # Cluster Access Entry
  # To add your AWS IAM user as the cluster admin
  enable_cluster_creator_admin_permissions = true

  tags = {
    Environment = "production"
    Terraform   = "true"
  }
}
