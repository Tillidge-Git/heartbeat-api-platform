resource "aws_launch_template" "heartbeat_app_instance_template" {
  name                   = "heartbeat_app_instance_template"
  image_id               = data.aws_ssm_parameter.app_instance_ami.value
  instance_type          = "t3.micro"
  user_data              = filebase64("${path.module}/user_data_instance_app.sh")
  vpc_security_group_ids = [aws_security_group.heartbeat_app_sg.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.app_instance_profile.name
  }

  credit_specification {
    cpu_credits = "standard"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_type           = "gp3"
      volume_size           = 8
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "heartbeat_app_instance"
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags = {
      Name = "heartbeat_app_root_volume"
    }
  }

  tags = {
    Name = "heartbeat_app_instance_template"
  }
}