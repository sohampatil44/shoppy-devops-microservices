# Create the SSH Key Pair in AWS using the public key we generated
resource "aws_key_pair" "app_key" {
  key_name   = var.key_name
  public_key = file("${path.root}/${var.key_name}.pub")
}

# The Launch Template tells the ASG EXACTLY how to build the EC2 instance
resource "aws_launch_template" "app" {
  name_prefix   = "devops-app"
  image_id      = "ami-0b6d9d3d33ba97d99"
  instance_type = "t2.micro" 
  key_name      = aws_key_pair.app_key.key_name

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [var.security_group_id]
  }

  user_data = filebase64("${path.module}/user_data.sh")

  tags = {
    Name = "devops-launch-template"
  }
}

# The Auto Scaling Group actually launches and manages the instances
resource "aws_autoscaling_group" "app_asg" {
  name                = "devops-asg"
  vpc_zone_identifier = var.public_subnets
  target_group_arns   = [var.target_group_arn]

  # We keep min, max, and desired at 1 to stay perfectly within the free tier!
  desired_capacity = 1
  min_size         = 1
  max_size         = 1

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "devops-asg-instance"
    propagate_at_launch = true
  }
}
