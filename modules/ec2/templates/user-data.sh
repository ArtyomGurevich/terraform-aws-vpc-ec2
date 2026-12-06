#!/bin/bash
#
# ============================================================
# EC2 Bootstrap & Hardening Script
# Environment: ${environment}
# OS Target:   Ubuntu 22.04 LTS
# Used by:     terraform-aws-vpc-ec2 / modules/ec2
# ============================================================
#
# NOTE: This file is processed by Terraform's templatefile().
#       Bash variables must be escaped as $${VAR} to avoid
#       Terraform interpolation. Only ${environment} is a
#       Terraform variable.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
LOG_FILE="/var/log/bootstrap-hardening.log"

# Redirect all output to console (visible in EC2 user-data logs) and file
exec > >(tee -a "$${LOG_FILE}") 2>&1

echo "============================================================"
echo " Starting EC2 hardening"
echo " Environment: ${environment}"
echo " Timestamp:   $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo "============================================================"

# ------------------------------------------------------------
# 1. System update & base packages
# ------------------------------------------------------------
echo "[1/11] Updating system packages..."
apt-get update -y
apt-get upgrade -y
apt-get install -y \
  ufw \
  fail2ban \
  unattended-upgrades \
  apt-listchanges \
  curl \
  vim \
  htop \
  auditd \
  libpam-pwquality \
  chrony

# ------------------------------------------------------------
# 2. Timezone (consistent logs, aligned with UTC-5 team)
# ------------------------------------------------------------
echo "[2/11] Setting timezone to UTC..."
timedatectl set-timezone UTC

# ------------------------------------------------------------
# 3. SSH hardening
# ------------------------------------------------------------
echo "[3/11] Hardening SSH..."
SSHD_HARDENING="/etc/ssh/sshd_config.d/01-hardening.conf"

cat > "$${SSHD_HARDENING}" << 'EOF'
# Managed by Terraform user-data — do not edit manually
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
AllowAgentForwarding no
AllowTcpForwarding no
EOF

# Validate config before restarting (prevents lockout)
sshd -t
systemctl restart ssh

# ------------------------------------------------------------
# 4. Firewall (UFW)
# ------------------------------------------------------------
echo "[4/11] Configuring UFW..."
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH'
ufw --force enable
ufw status verbose

# ------------------------------------------------------------
# 5. Fail2ban (brute-force protection)
# ------------------------------------------------------------
echo "[5/11] Configuring fail2ban..."
cat > /etc/fail2ban/jail.local << 'EOF'
[DEFAULT]
bantime  = 3600
findtime = 600
maxretry = 5
backend  = systemd

[sshd]
enabled = true
port    = ssh
EOF

systemctl enable fail2ban
systemctl restart fail2ban

# ------------------------------------------------------------
# 6. Unattended security upgrades
# ------------------------------------------------------------
echo "[6/11] Enabling unattended upgrades..."
cat > /etc/apt/apt.conf.d/20auto-upgrades << 'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

systemctl enable unattended-upgrades
systemctl restart unattended-upgrades

# ------------------------------------------------------------
# 7. Kernel / network hardening (sysctl)
# ------------------------------------------------------------
echo "[7/11] Applying sysctl hardening..."
cat > /etc/sysctl.d/99-hardening.conf << 'EOF'
# Reverse path filtering (anti-spoofing)
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1

# Ignore ICMP redirects
net.ipv4.conf.all.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0

# Ignore source-routed packets
net.ipv4.conf.all.accept_source_route = 0
net.ipv6.conf.all.accept_source_route = 0

# SYN flood protection
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5

# Log martian packets
net.ipv4.conf.all.log_martians = 1

# Disable IPv6 router advertisements
net.ipv6.conf.all.accept_ra = 0
EOF

sysctl --system

# ------------------------------------------------------------
# 8. Auditd rules (file integrity monitoring)
# ------------------------------------------------------------
echo "[8/11] Configuring auditd rules..."
cat > /etc/audit/rules.d/hardening.rules << 'EOF'
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k sudoers
-w /etc/ssh/sshd_config -p wa -k sshd
EOF

systemctl enable auditd
systemctl restart auditd

# ------------------------------------------------------------
# 9. Password policy
# ------------------------------------------------------------
echo "[9/11] Enforcing password policy..."
cat > /etc/security/pwquality.conf << 'EOF'
minlen = 12
dcredit = -1
ucredit = -1
lcredit = -1
ocredit = -1
maxrepeat = 3
EOF

# ------------------------------------------------------------
# 10. Disable unnecessary services
# ------------------------------------------------------------
echo "[10/11] Disabling unnecessary services..."
systemctl disable --now cups 2>/dev/null || true
systemctl disable --now avahi-daemon 2>/dev/null || true

# ------------------------------------------------------------
# 11. Final report
# ------------------------------------------------------------
echo "[11/11] Generating final report..."
{
  echo "============================================================"
  echo " Hardening completed at $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  echo "============================================================"
  echo ""
  echo "--- UFW status ---"
  ufw status verbose
  echo ""
  echo "--- Fail2ban status ---"
  fail2ban-client status sshd 2>/dev/null || echo "fail2ban not yet active"
  echo ""
  echo "--- Listening ports ---"
  ss -tulpn
} | tee -a "$${LOG_FILE}"

echo "Bootstrap complete."
