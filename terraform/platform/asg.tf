resource "aws_autoscaling_group" "heartbeat_asg" { #creating the asg resource
  name                      = "heartbeat_asg"
  max_size                  = 5                                                                        # max size can be altered later but for now works for testing all values will be refined
  min_size                  = 2                                                                        #Min as asg will scale across to az naturally and we want avability for az outage
  health_check_type         = "ELB"                                                                    # Cover ours ALB HC on /200 for app
  health_check_grace_period = 300                                                                      # decent grace for cpvrage on app inst boot up can be rfined
  vpc_zone_identifier       = [aws_subnet.heartbeat_priv_sub_A.id, aws_subnet.heartbeat_priv_sub_B.id] #Subents for asg identified

  launch_template {
    id      = aws_launch_template.heartbeat_app_instance_template.id #Launch temp createed in ec2 for app instance passed in
    version = "$Latest"                                              # ALWAYS use latest version
  }
}

resource "aws_autoscaling_policy" "asg_target_track_policy" {       #Policy for asg to use to for sclaing logic 
  autoscaling_group_name = aws_autoscaling_group.heartbeat_asg.name #Associate asg with the policy
  name                   = "asg_target_track_policy"
  policy_type            = "TargetTrackingScaling" # Polciy type is taregt tarcking for the belwo
  target_tracking_configuration {
    target_value = 100 # Value is high atm waf rules wont allow it to get this high but this is the target value for a sclaing event can be refined
    predefined_metric_specification {
      predefined_metric_type = "ALBRequestCountPerTarget" #Using predefined albrequestcount 
      resource_label         = "${aws_lb.heartbeat_alb.arn_suffix}/${aws_lb_target_group.heartbeat_alb_target_group.arn_suffix}"
    } #Using arn suffix created path to point tarcking first at correct alb then the target target group associated with that alb

  }
}


resource "aws_autoscaling_traffic_source_attachment" "heartbeat_asg_traffic_source" { #Traffic source ays what tarffic is sent to asg for scaling its our alb
  autoscaling_group_name = aws_autoscaling_group.heartbeat_asg.id                     #Assoicate with our asg

  traffic_source {
    identifier = aws_lb_target_group.heartbeat_alb_target_group.arn # Traffic from our target group alb
    type       = "elbv2"
  }
}
