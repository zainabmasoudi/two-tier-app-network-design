resource "aws_launch_template" "web_lt" {
  name_prefix             = "WordPress"
  image_id                = var.ami_id
  instance_type           = var.instance_type
  key_name                = "epickbook"
  vpc_security_group_ids  = [var.ec2_sg_id]

  # Just read the script file, no map
  #user_data = base64encode(templatefile("${path.module}/scripts/script.sh"))
  user_data = base64encode(templatefile("${path.module}/scripts/script.sh.tpl", {
  db_name     = var.db_name
  db_user     = var.db_user
  db_password = var.db_password
  db_host     = var.db_host
}))
}

resource "aws_autoscaling_group" "web_asg" {
  name                = "ha-web-asg"
  max_size            = 4
  min_size            = 2
  desired_capacity    = 2
  vpc_zone_identifier = var.public_subnet_ids

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }

  target_group_arns         = [var.alb_target_group_arn]
  health_check_type         = "EC2"
  health_check_grace_period = 60

  tag {
    key                 = "Name"
    value               = "ha-web"
    propagate_at_launch = true
  }
}