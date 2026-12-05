# The vault root token and recovery key saved to AWS secrets manager

resource "aws_secretsmanager_secret" "vault-root-token" {
  name                    = "${var.name}-root-token"
  description             = "Vault root token"
  recovery_window_in_days = var.recovery_window_in_days
}

resource "aws_secretsmanager_secret" "vault-recovery-key" {
  name                    = "${var.name}-recovery-key"
  description             = "Vault recovery key"
  recovery_window_in_days = var.recovery_window_in_days
}
