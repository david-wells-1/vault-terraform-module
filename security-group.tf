resource "aws_security_group" "sg-vault-lb" {
  vpc_id = var.vpc_id
  name   = "${var.name}-lb-security-group"
}

resource "aws_security_group_rule" "lb-ingress_1" {
  for_each          = toset(var.ingress_cidrs)
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = [each.value]
  security_group_id = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group_rule" "lb-ingress_2" {
  for_each          = toset(var.ingress_cidrs)
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = [each.value]
  security_group_id = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group_rule" "lb-egress_2" {
  type                     = "egress"
  from_port                = 8200
  to_port                  = 8200
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.sg-vault.id
  security_group_id        = aws_security_group.sg-vault-lb.id
}

resource "aws_security_group" "sg-vault" {
  vpc_id = var.vpc_id
  name   = "${var.name}-security-group"
}

resource "aws_security_group_rule" "ingress_1" {
  for_each          = toset(var.ingress_cidrs)
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = [each.value]
  security_group_id = aws_security_group.sg-vault.id
}

resource "aws_security_group_rule" "ingress_2" {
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
