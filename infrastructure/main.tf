resource "aws_launch_template" "maquina" {
  image_id             = data.aws_ami.ubuntu.id
  instance_type        = var.instancia
  key_name             = var.chave
  vpc_security_group_ids = [aws_security_group.acesso_geral.id]
  tags = {
    Name = "Terraform Ansible ${var.ambiente}"
  }
  depends_on = [aws_key_pair.chaveSSH]
  user_data  = var.producao ? filebase64("ansible.sh") : ""
}

resource "aws_autoscaling_group" "grupo" {
  availability_zones = ["${var.regiao_aws}a", "${var.regiao_aws}b"]
  name               = var.nomeGrupo
  max_size           = var.maximo
  min_size           = var.minimo
  launch_template {
    id      = aws_launch_template.maquina.id
    version = "$Latest"
  }
  target_group_arns = var.producao ? [aws_lb_target_group.alvo_LoadBalancer[0].arn] : []
}

resource "aws_autoscaling_policy" "escala_producao" {
  count = var.producao ? 1 : 0
  name = "terraform-scala"
  autoscaling_group_name = var.nomeGrupo
  policy_type = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50.0
  }
}

resource "aws_default_subnet" "subnet_1" {
  availability_zone = "${var.regiao_aws}a"
}

resource "aws_default_subnet" "subnet_2" {
  availability_zone = "${var.regiao_aws}b"
}

resource "aws_default_vpc" "vpc_default" {

}

resource "aws_lb" "loadBalancer" {
  count = var.producao ? 1 : 0
  name               = "meu-loadbalancer"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.acesso_geral.id]
  subnets            = [aws_default_subnet.subnet_1.id, aws_default_subnet.subnet_2.id]
}

resource "aws_lb_target_group" "alvo_LoadBalancer" {
  count = var.producao ? 1 : 0
  name     = "maquinasAlvo"
  port     = "8000"
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.vpc_default.id
}

resource "aws_lb_listener" "entrada_LoadBalancer" {
  count = var.producao ? 1 : 0
  load_balancer_arn = aws_lb.loadBalancer[0].arn
  port              = "8000"
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alvo_LoadBalancer[0].arn
  }
}

resource "aws_key_pair" "chaveSSH" {
  key_name   = var.chave
  public_key = file("${var.chave}.pub")
}
