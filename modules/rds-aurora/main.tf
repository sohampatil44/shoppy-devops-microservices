# DB Subnet Group
resource "aws_db_subnet_group" "aurora_subnet_group" {
  name       = "${var.project_name}-aurora-subnet-group"
  subnet_ids = var.private_subnets

  tags = {
    Name = "${var.project_name}-aurora-subnet-group"
  }
}

# Security Group for Aurora
resource "aws_security_group" "aurora_sg" {
  name        = "${var.project_name}-aurora-sg"
  description = "Allow MySQL traffic from EKS"
  vpc_id      = var.vpc_id

  ingress {
    description = "MySQL from VPC"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    # In production, we'd restrict this specifically to the EKS nodes' security group.
    # For now, we allow the entire VPC CIDR for simplicity.
    cidr_blocks = [var.vpc_cidr] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-aurora-sg"
  }
}

# Aurora Cluster
module "aurora" {
  source  = "terraform-aws-modules/rds-aurora/aws"
  version = "~> 8.0"

  name           = "${var.project_name}-aurora-cluster"
  engine         = "aurora-mysql"
  engine_version = "8.0"
  
  # Serverless v2 configuration (Cost-effective for testing)
  serverlessv2_scaling_configuration = {
    min_capacity = 0.5
    max_capacity = 2.0
  }

  instance_class = "db.serverless"
  instances = {
    1 = {}
  }

  vpc_id               = var.vpc_id
  db_subnet_group_name = aws_db_subnet_group.aurora_subnet_group.name
  vpc_security_group_ids = [aws_security_group.aurora_sg.id]

  # Database settings
  database_name          = "ecommerce_platform"
  master_username        = "admin"
  manage_master_user_password = false
  master_password        = var.db_password # We pass this in from Secrets Manager later!

  skip_final_snapshot = true # So we can destroy it easily during learning

  tags = {
    Environment = "production"
    Terraform   = "true"
  }
}
