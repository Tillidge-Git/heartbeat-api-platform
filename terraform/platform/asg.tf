resource "aws_autoscaling_group" "heartbeat_asg" {
  #checkov:skip=CKV_AWS_153:Instance and volume tags are set by the launch template tag_specifications.
  name                      = "heartbeat_asg"
  max_size                  = 5
  min_size                  = 2
  health_check_type         = "ELB"
  health_check_grace_period = 300
  vpc_zone_identifier       = [aws_subnet.heartbeat_priv_sub_A.id, aws_subnet.heartbeat_priv_sub_B.id] #Subents for asg identified

  enabled_metrics = ["GroupDesiredCapacity"]


  launch_template {
    id      = aws_launch_template.heartbeat_app_instance_template.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "asg_target_track_policy" {
  autoscaling_group_name = aws_autoscaling_group.heartbeat_asg.name
  name                   = "asg_target_track_policy"
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    target_value = 100
    predefined_metric_specification {
      predefined_metric_type = "ALBRequestCountPerTarget"
      resource_label         = "${aws_lb.heartbeat_alb.arn_suffix}/${aws_lb_target_group.heartbeat_alb_target_group.arn_suffix}"
    }

  }
}


resource "aws_autoscaling_traffic_source_attachment" "heartbeat_asg_traffic_source" {
  autoscaling_group_name = aws_autoscaling_group.heartbeat_asg.id

  traffic_source {
    identifier = aws_lb_target_group.heartbeat_alb_target_group.arn
    type       = "elbv2"
  }
}
