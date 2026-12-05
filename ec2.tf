locals {
  rendered_template = templatefile("${path.module}/template.tpl", {
    region              = var.region
    dynamodb-table      = aws_dynamodb_table.vault-table.arn
    unseal-key          = aws_kms_key.vault-unseal-key.id
    instance-role       = aws_iam_role.vault-kms-unseal.name
    vault_instance_role = "arn:aws:iam:${var.region}:${var.account}:role/${aws_iam_role.vault-kms-unseal.name}"
    secret_token_id     = aws_secretsmanager_secret.vault-root-token.id
    secret_recovery_id  = aws_secretsmanager_secret.vault-recovery-key.id
    vault_version       = var.vault_version
  })
}

resource "aws_key_pair" "ssh-keypair" {
  key_name   = "${var.name}-kep-pair"
  public_key = var.ssh_public_key
}

# EC2 instance for the vault server
resource "aws_instance" "vault" { # deletion protection neeeded
  ami                         = var.ami
  key_name                    = aws_key_pair.ssh-keypair.id
  instance_type               = var.aws_instance_type
  subnet_id                   = var.instance_subnet_id
  vpc_security_group_ids      = [aws_security_group.sg-vault.id]
  associate_public_ip_address = var.associate_public_ip_address
  iam_instance_profile        = aws_iam_instance_profile.vault-kms-unseal.name
  user_data                   = local.rendered_template

  root_block_device {
    volume_size = var.root_volume_size
  }

  # The vault instance needs the unseal key and dynamodb table in place before it launches.
  depends_on = [aws_kms_key.vault-unseal-key, aws_dynamodb_table.vault-table]
}
