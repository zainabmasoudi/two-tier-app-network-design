# Create ALB
resource "aws_lb" "ha_alb" {
  name               = "ha-alb"
  internal           = false                # expose ALB to the public 
  load_balancer_type = "application"        # ALB works at application layer 
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name = "ha-alb"
  }
}

# Create Target Group (for EC2 instances) to tell ALB where to send the traffic 
resource "aws_lb_target_group" "ha_tg" {
  name     = "ha-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  target_type = "instance"           # in here target is instace, it could be lambda or ip

  health_check {
    path                = "/"        # ALB sends HTTP GET / to check if instance is healthy.
    interval            = 30         # Check every 30 seconds.
    timeout             = 5
    healthy_threshold   = 2          # Consider healthy after 2 successful checks.
    unhealthy_threshold = 2          # Consider unhealthy after 2 failures.
    matcher             = "200-399"  # Accept HTTP status codes 200–399 as healthy.
  }

  tags = {
    Name = "ha-tg"
  }
}

# Create Listener for HTTP. 
# The listener accepts incoming requests on the ALB and forwards them to the target group.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.ha_alb.arn
  port              = "80"            # ALB listens on port 80 (HTTP).
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ha_tg.arn   # forward all traffic to target group ha_tg
  }
}