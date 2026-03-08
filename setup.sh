#!/bin/bash
# ==============================================
# selfhosted-ai - Setup Script
# ==============================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔═══════════════════════════════════════╗"
echo "║        🤖 selfhosted-ai Setup         ║"
echo "║   Your private AI stack in minutes    ║"
echo "╚═══════════════════════════════════════╝"
echo -e "${NC}"

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker not found. Install Docker first:${NC}"
    echo "   https://docs.docker.com/get-docker/"
    exit 1
fi

# Check Docker Compose
if ! docker compose version &> /dev/null; then
    echo -e "${RED}❌ Docker Compose not found.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Docker found${NC}"

# Copy .env if not exists
if [ ! -f .env ]; then
    cp .env.example .env
    echo -e "${YELLOW}📝 Created .env file - please fill in your API keys${NC}"
    echo ""
    echo "Required:"
    echo "  - ANTHROPIC_API_KEY or GEMINI_API_KEY"
    echo "  - OPENCLAW_GATEWAY_TOKEN (random secret)"
    echo "  - COUCHDB_PASSWORD"
    echo "  - WG_HOST (your public IP: $(curl -s ipv4.icanhazip.com 2>/dev/null || echo 'unknown'))"
    echo "  - WG_PASSWORD (min 12 chars)"
    echo ""
    echo -e "${YELLOW}Edit .env then run ./setup.sh again${NC}"
    exit 0
fi

# Load env
source .env

# Validate required vars
MISSING=0
for var in ANTHROPIC_API_KEY OPENCLAW_GATEWAY_TOKEN COUCHDB_PASSWORD WG_HOST WG_PASSWORD; do
    if [ -z "${!var}" ] || [[ "${!var}" == *"your_"* ]] || [[ "${!var}" == *"change_me"* ]]; then
        echo -e "${RED}❌ Missing or default value: $var${NC}"
        MISSING=1
    fi
done

if [ $MISSING -eq 1 ]; then
    echo -e "${YELLOW}Please update your .env file and try again${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Environment configured${NC}"

# Create data directories
echo "📁 Creating data directories..."
mkdir -p data/openclaw/config data/openclaw/workspace
mkdir -p data/obsidian
mkdir -p data/couchdb
mkdir -p data/wireguard
mkdir -p data/nginx/data data/nginx/letsencrypt

echo -e "${GREEN}✅ Directories created${NC}"

# Load kernel modules for WireGuard
echo "🔧 Loading kernel modules..."
sudo modprobe wireguard 2>/dev/null || true
sudo modprobe ip6_tables 2>/dev/null || true
sudo modprobe ip6table_nat 2>/dev/null || true
sudo modprobe iptable_nat 2>/dev/null || true

# Make persistent
echo -e "wireguard\nip6_tables\nip6table_nat\niptable_nat" | sudo tee /etc/modules-load.d/selfhosted-ai.conf > /dev/null

echo -e "${GREEN}✅ Kernel modules loaded${NC}"

# Setup CouchDB
echo "🗄️  Setting up CouchDB..."

# Setup NAT for WireGuard
IFACE=$(ip route | grep default | awk '{print $5}' | head -1)
echo "🔐 Setting up NAT on interface: $IFACE"
sudo iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o $IFACE -j MASQUERADE 2>/dev/null || true

# Pull images
echo "📦 Pulling Docker images..."
docker compose pull

# Start services
echo "🚀 Starting services..."
docker compose up -d

echo ""
sleep 5

# Setup CouchDB database
echo "🗄️  Configuring CouchDB..."
sleep 5
curl -s -u "${COUCHDB_USER}:${COUCHDB_PASSWORD}" -X PUT "http://localhost:5984/obsidian-livesync" > /dev/null 2>&1 || true
curl -s -u "${COUCHDB_USER}:${COUCHDB_PASSWORD}" -X PUT "http://localhost:5984/_node/nonode@nohost/_config/httpd/enable_cors" -d '"true"' > /dev/null 2>&1 || true
curl -s -u "${COUCHDB_USER}:${COUCHDB_PASSWORD}" -X PUT "http://localhost:5984/_node/nonode@nohost/_config/cors/origins" -d '"app://obsidian.md,capacitor://localhost,http://localhost"' > /dev/null 2>&1 || true
curl -s -u "${COUCHDB_USER}:${COUCHDB_PASSWORD}" -X PUT "http://localhost:5984/_node/nonode@nohost/_config/cors/credentials" -d '"true"' > /dev/null 2>&1 || true
curl -s -u "${COUCHDB_USER}:${COUCHDB_PASSWORD}" -X PUT "http://localhost:5984/_node/nonode@nohost/_config/cors/methods" -d '"GET, PUT, POST, HEAD, DELETE"' > /dev/null 2>&1 || true

echo ""
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════╗"
echo "║        ✅ Setup Complete!                  ║"
echo "╠═══════════════════════════════════════════╣"
echo "║                                           ║"
echo "║  🤖 OpenClaw (Jarvis)                     ║"
echo "║     http://localhost:18789                ║"
echo "║                                           ║"
echo "║  📓 Obsidian                              ║"
echo "║     http://localhost:3000                 ║"
echo "║                                           ║"
echo "║  🔐 WireGuard VPN                         ║"
echo "║     http://localhost:51821                ║"
echo "║                                           ║"
echo "║  🌐 Nginx Proxy Manager                   ║"
echo "║     http://localhost:8181                 ║"
echo "║     Default: admin@example.com / changeme ║"
echo "║                                           ║"
echo "║  🗄️  CouchDB                               ║"
echo "║     http://localhost:5984/_utils          ║"
echo "║                                           ║"
echo "╚═══════════════════════════════════════════╝"
echo -e "${NC}"
echo "📖 Full docs: https://github.com/arodirohit/selfhosted-ai"
echo ""
