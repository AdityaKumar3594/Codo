#!/usr/bin/env bash
set -e

echo "=========================================="
echo " Setting up Codo VM Environment (Ubuntu) "
echo "=========================================="

# 1. Update packages
echo "--> Updating system packages..."
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl gnupg lsb-release git iptables-persistent netfilter-persistent

# 2. Install Docker & Docker Compose Plugin
if ! command -v docker &> /dev/null; then
    echo "--> Installing Docker..."
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update -y
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
else
    echo "--> Docker is already installed."
fi

# 3. Add current user to docker group
sudo usermod -aG docker "$USER"

# 4. Open Ports 80 & 443 in Ubuntu firewall (Crucial for Oracle Cloud VM)
echo "--> Configuring firewall rules for HTTP (80) & HTTPS (443)..."
sudo iptables -I INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -I INPUT -p tcp --dport 443 -j ACCEPT
sudo netfilter-persistent save

# 5. Create 2GB Swap if not exists (stabilizes memory during builds)
if [ ! -f /swapfile ]; then
    echo "--> Creating 2GB swap file for build stability..."
    sudo fallocate -l 2G /swapfile || sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

# 6. Oracle Cloud Idle Reclamation Prevention (harmless 30s pulse every 6 hours)
KEEPALIVE_CRON="0 */6 * * * dd if=/dev/urandom of=/dev/null bs=1M count=500 status=none"
(crontab -l 2>/dev/null | grep -F "urandom of=/dev/null") || (crontab -l 2>/dev/null; echo "$KEEPALIVE_CRON") | crontab -

echo ""
echo "=========================================================="
echo " Setup complete! "
echo " IMPORTANT: Log out and log back into SSH to apply Docker "
echo " group permissions before running ./deploy.sh:            "
echo "   exit"
echo "   ssh ubuntu@<YOUR_VM_IP>"
echo "=========================================================="

