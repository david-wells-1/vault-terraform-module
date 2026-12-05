resource "aws_security_group" "sg-vault-lb" {
  vpc_id = "vpc-08eb07ddf62c5d4e1"
  name   = "Vault LB SG"
  tags   = var.tags
}

resource "aws_security_group" "sg-vault" {
  vpc_id = "vpc-08eb07ddf62c5d4e1"
  name   = "Vault SG"
  tags   = var.tags
}

resource "aws_security_group_rule" "lb-ingress_1" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = [var.my_ip]
  security_group_id = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group_rule" "lb-ingress_2" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = [var.my_ip]
  security_group_id = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group_rule" "lb-egress_1" {
  type                     = "egress"
  from_port                = 8200
  to_port                  = 8200
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg-vault.id
  security_group_id        = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group_rule" "ingress_1" {
  type                     = "ingress"
  from_port                = 8200
  to_port                  = 8200
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg-vault-lb.id
  security_group_id        = aws_security_group.sg-vault.id
}

resource "aws_security_group_rule" "egress_1" {
  type              = "egress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg-vault.id
}

resource "aws_security_group_rule" "egress_2" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.sg-vault.id
}
