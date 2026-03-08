# 🤖 selfhosted-ai

> Your own private AI assistant stack — runs on your server, your data stays yours.

![License](https://img.shields.io/badge/license-MIT-blue)
![Docker](https://img.shields.io/badge/docker-required-blue)
![Platform](https://img.shields.io/badge/platform-linux-lightgrey)

---

## ✨ What is this?

**selfhosted-ai** is a one-command setup that gives you:

| Service | What it does |
|---------|-------------|
| 🤖 **Jarvis (OpenClaw)** | Your private AI assistant — talks via WhatsApp, webchat, and more |
| 📓 **Obsidian** | Beautiful note-taking with AI integration |
| 🔐 **WireGuard VPN** | Access everything securely from anywhere |
| 🌐 **Nginx Proxy Manager** | HTTPS for all your services |
| 🗄️ **CouchDB** | Sync Obsidian across all your devices |

**Your data never leaves your server.** No subscriptions to Notion, no data sent to Big Tech, no monthly fees beyond your own API keys.

---

## 🚀 Quick Start

### Requirements
- Linux server (Ubuntu 22.04+ recommended)
- 4GB RAM minimum (8GB recommended)
- Docker + Docker Compose
- An Anthropic or Gemini API key

### Install

```bash
git clone https://github.com/arodirohit/selfhosted-ai
cd selfhosted-ai
./setup.sh
```

The script will:
1. Create your `.env` config file
2. Ask you to fill in your API keys
3. Set up everything automatically
4. Print access URLs when done

---

## ⚙️ Configuration

After first run, edit `.env`:

```bash
# Required
ANTHROPIC_API_KEY=sk-ant-...    # Get from console.anthropic.com
GEMINI_API_KEY=AIza...           # Get from aistudio.google.com
OPENCLAW_GATEWAY_TOKEN=secret    # Any random string
COUCHDB_PASSWORD=strongpassword
WG_HOST=1.2.3.4                  # Your server's public IP
WG_PASSWORD=strongpassword12     # Min 12 chars
```

Then run `./setup.sh` again.

---

## 📱 Access Your Stack

After setup, access everything at:

| Service | URL |
|---------|-----|
| 🤖 Jarvis Chat | `http://your-ip:18789` |
| 📓 Obsidian | `http://your-ip:3000` |
| 🔐 WireGuard | `http://your-ip:51821` |
| 🌐 Nginx | `http://your-ip:8181` |
| 🗄️ CouchDB | `http://your-ip:5984/_utils` |

---

## 🔐 WireGuard VPN Setup

Connect to your server from anywhere:

1. Open WireGuard UI at `http://your-ip:51821`
2. Click **+ Add Client** for each device
3. Scan QR code with WireGuard mobile app
4. Toggle VPN on — done!

**Port forward UDP 51820** on your router to your server IP.

---

## 📓 Obsidian Sync (All Devices)

Sync your notes across phone, tablet, laptop:

1. Install **Self-hosted LiveSync** plugin in Obsidian
2. Configure:
   - URI: `http://your-ip:5984`
   - Username: your COUCHDB_USER
   - Password: your COUCHDB_PASSWORD
   - Database: `obsidian-livesync`
3. Repeat on all devices

---

## 🤖 Jarvis Setup

Connect Jarvis to WhatsApp:
1. Open `http://your-ip:18789`
2. Go to Channels → WhatsApp
3. Scan QR code
4. Message yourself on WhatsApp!

Jarvis can:
- Answer questions
- Remember things about you
- Read/write Obsidian notes
- Search the web
- Control your browser
- Send proactive reminders

---

## 📁 Data Storage

All data is stored locally under `./data/`:
```
data/
├── openclaw/     # AI config + workspace + memory
├── obsidian/     # Your notes vault
├── couchdb/      # Sync database
├── wireguard/    # VPN configs
└── nginx/        # Proxy config + SSL certs
```

Backup = just copy the `data/` folder.

---

## 🔄 Updates

```bash
docker compose pull
docker compose up -d
```

---

## 🛠️ Useful Commands

```bash
# View all running services
docker compose ps

# View logs
docker compose logs -f openclaw
docker compose logs -f wireguard

# Restart a service
docker compose restart openclaw

# Stop everything
docker compose down

# Full reset (⚠️ deletes data)
docker compose down -v
```

---

## 🗺️ Roadmap

- [ ] One-click cloud deploy (DigitalOcean, Hetzner)
- [ ] Web-based setup wizard
- [ ] Automatic SSL via Let's Encrypt
- [ ] Telegram + Signal channel support
- [ ] Automatic backups to S3
- [ ] Multi-user support
- [ ] Mobile app

---

## 🤝 Contributing

PRs welcome! Check out [CONTRIBUTING.md](CONTRIBUTING.md)

---

## 📄 License

MIT — use it, modify it, share it.

---

## ⭐ Support

If this helped you, give it a star! ⭐

Built with ❤️ by [Rohit Arodi](https://linkedin.com/in/arodirohit)
