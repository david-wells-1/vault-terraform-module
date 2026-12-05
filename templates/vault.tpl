#!/bin/bash

set -xe

# Send userdata to log
[[ ! -d /var/log/userdata ]] && mkdir -p /var/log/userdata/
exec > >(tee /var/log/userdata/userdata.log | logger -t user-data -s 2>/dev/console) 2>&1

# Install updates
yum update -y

# Configure CloudWatch logs agent
yum install amazon-cloudwatch-agent -y
# aws s3 cp s3://${vault_bucket}/config.json /opt/aws/amazon-cloudwatch-agent/bin/
# mkdir -p /usr/share/collectd/
# touch /usr/share/collectd/types.db
# /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json -s

# # Install jq
# wget https://github.com/stedolan/jq/releases/download/jq-1.6/jq-linux64
# chmod +x jq-linux64
# mv jq-linux64 /usr/bin/jq

# Download vault from hashicorp
wget https://releases.hashicorp.com/vault/${vault_version}/vault_${vault_version}_linux_amd64.zip -O /tmp/vault.zip


wget https://releases.hashicorp.com/vault/2.2.2/vault_2.2.2_linux_amd64.zip -O /tmp/vault.zip

# Unzip /tmp/vault.zip to /usr/bin/vault
unzip /tmp/vault.zip -d /usr/bin/ && rm -f /tmp/vault.zip

# Setup vault user
groupadd --force --system vault
if ! getent passwd vault >/dev/null; then
    adduser --system --gid vault --no-create-home --comment "vault owner" --shell /bin/false vault >/dev/null
fi

# Login profile picked up when users log into the instance
cat << EOF > /etc/profile.d/vault.sh
export VAULT_ADDR=https://127.0.0.1:8200
export VAULT_SKIP_VERIFY=true
EOF

# Systemd service for vault
cat > /usr/lib/systemd/system/vault.service <<-EOF
[Unit]
Description=Vault Service
Requires=network-online.target
After=network-online.target
[Service]
Restart=on-failure
PermissionsStartOnly=true
ExecStartPre=/sbin/setcap 'cap_ipc_lock=+ep' /bin/vault
ExecStart=/bin/vault server -config /etc/vault/vault.conf
ExecReload=/bin/kill -HUP $MAINPID
KillSignal=SIGTERM
User=vault
Group=vault
[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload && systemctl enable vault

mkdir /etc/vault

openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 -nodes \
  -keyout /etc/vault/vault_ssl.key -out /etc/vault/vault_ssl.crt -subj "/CN=vault.local"

cat > /etc/vault/vault.conf <<-EOF
listener "tcp" {
    address = "0.0.0.0:8200"
    cluster_address = "0.0.0.0:8201"
    tls_cert_file = "/etc/vault/vault_ssl.crt"
    tls_key_file = "/etc/vault/vault_ssl.key"
}

ui = true

storage "dynamodb" {
    region          = "${region}"
    table           = "${dynamodb-table}"
    read_capacity   = 3
    write_capacity  = 3
}

seal "awskms" {
    region      = "${region}"
    kms_key_id  = "${unseal-key}"
}
EOF

chown -R vault:vault /etc/vault
chmod -R 0644 /etc/vault/*

mkdir /var/log/vault
chown vault:vault /var/log/vault

systemctl start vault

# Give vault time to properly start and pull the awskms key.
sleep 10

export VAULT_ADDR=https://127.0.0.1:8200
export VAULT_SKIP_VERIFY=true

# Check if vault is already initialised
INITIALIZED=$(curl $VAULT_ADDR/v1/sys/init | jq '.initialized')

if [ "$${INITIALIZED}" != "true" ]; then
    echo "[] Vault DB not initialised, initialising now"
    ## Initialise vault and save token and unseal key
    vault operator init -recovery-shares=1 -recovery-threshold=1 2>&1 | tee ~/vault-init-out.txt
    echo "[] Vault status output"
    vault status | tee -a ~/vault-status.txt

    # Get the VAULT_TOKEN so we can interact with vault
    export VAULT_TOKEN=$(grep '^Initial Root Token:' ~/vault-init-out.txt | awk '{print $NF}')

    # Get the unseal key
    export RECOVERY_KEY=$(grep '^Recovery Key' ~/vault-init-out.txt | awk '{print $NF}')

    # Save the root token and recovery key to aws secrets manager, then we can delete ~/vault-init-out.txt
    # The secret resources have already been created by terraform (secrets-manager.tf)
    aws secretsmanager update-secret --secret-id ${secret_token_id} --secret-string  "$${VAULT_TOKEN}" --region ${region}
    aws secretsmanager update-secret --secret-id ${secret_recovery_id} --secret-string "$${RECOVERY_KEY}" --region ${region}

    # Remove the temp file which has the root token details
    rm -f ~/vault-init-out.txt
else
    # Vault already initialised, which means the db is up which has our role, so login with that role, then exit this script.
    echo "[] Vault DB already initialised. Check we can login with aws method and exit"
    vault login -method=aws role=admin
    echo "[] Userdata finished."
    exit
fi

# Enable vault logging
vault audit enable file file_path=/var/log/vault/vault.log

# Enable the vault aws and kv engines
vault auth enable aws
vault auth enable userpass
vault secrets enable -path=secrets/${secrets} -version=2 kv

# Create the admin policy
cat > /var/tmp/admin-policy.hcl <<-EOF
path "sys/health"
{
  capabilities = ["read", "sudo"]
}
path "sys/policies/acl"
{
  capabilities = ["list"]
}
path "sys/policies/acl/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "auth/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "sys/auth/*"
{
  capabilities = ["create", "update", "delete", "sudo"]
}
path "sys/auth"
{
  capabilities = ["read"]
}
path "secrets/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "sys/mounts/*"
{
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
path "sys/mounts"
{
  capabilities = ["read"]
}
EOF

# Create the admin policy in vault
vault policy write "admin-policy" /var/tmp/admin-policy.hcl

# # Create the secrets policy in vault
# vault policy write "${secrets}-policy" /var/tmp/${secrets}-policy.hcl

# Give this instance admin privileges to vault, tied to this instances vault_instance_role.
vault write \
    auth/aws/role/admin \
    auth_type=iam \
    policies=admin-policy \
    max_ttl=1h \
    bound_iam_principal_arn=${vault_instance_role}

echo "[] Userdata finished."
