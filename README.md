# ================================
# Strapi Setup on AWS EC2 (t3.micro)
# ================================

# 1️⃣ EC2 Setup (manual, via AWS console)
# - Launched Ubuntu 22.04 t3.micro
# - Created key pair: abin.key
# - Security group rules:
#   SSH (22) → 0.0.0.0/0
#   HTTP (80) → 0.0.0.0/0
#   Custom TCP (1337) → 0.0.0.0/0

# 2️⃣ Remove old Node versions
sudo apt remove -y nodejs npm
sudo apt autoremove -y

# 3️⃣ Install Node 20 LTS
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node -v   # should show v20.x
npm -v    # should show npm 10.x

# 4️⃣ Install build tools for compiling native modules
sudo apt install -y build-essential python3 g++

# 5️⃣ Setup swap (needed for t3.micro 1GB RAM)
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
free -h   # verify swap

# 6️⃣ Create Strapi project folder
mkdir ~/strapi-app
cd ~/strapi-app

# 7️⃣ Install Strapi v4 project (SQLite, quickstart, no cloud)
npx create-strapi-app@4 . --quickstart --no-run --skip-cloud

# 8️⃣ Install dependencies (rebuild if needed)
npm install --build-from-source

# 9️⃣ Run Strapi in development mode (bind to all interfaces for external access)
npm run develop -- --host 0.0.0.0

# 10️⃣ Access admin panel
# Open in browser: http://<EC2-PUBLIC-IP>:1337/admin
# Create your admin account and start using Strapi

# 11️⃣ Stopping Strapi
# Press CTRL + C (if running in foreground)

# 12️⃣ Running in background (optional)
# nohup npm run develop -- --host 0.0.0.0 > strapi.log 2>&1 &

# 13️⃣ Stop background process
# ps aux | grep node
# kill <PID>

# ================================
# Notes:
# - SQLite is used for simplicity.
# - Swap is required on t3.micro.
# - Node 20 required for Strapi v4 (Node 22 incompatible).
# - First install may take 5–10 min due to compiling dependencies.
# ================================


