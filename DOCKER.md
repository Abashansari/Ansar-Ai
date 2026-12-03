# Docker & AWS EC2 Deployment Guide — Ansar AI

This guide explains how **Ansar AI** is containerized for production and how to build, run, maintain, and deploy it locally or on an **AWS EC2 Ubuntu** server.

---

## 1. Docker Architecture Overview

Ansar AI uses a **3-stage multi-stage `Dockerfile`** based on `node:20-alpine` and Next.js `output: "standalone"`:

1. **`deps` stage** — Installs exact npm dependencies via `npm ci` using `package.json` and `package-lock.json` for optimal layer caching.
2. **`builder` stage** — Compiles the TypeScript / Next.js application (`npm run build`) with `output: "standalone"` (configured in `next.config.ts`). Public `NEXT_PUBLIC_*` variables are supplied as build arguments so Next.js can inline them into client bundles without baking any secrets into image layers.
3. **`runner` stage** — Minimal production runtime containing only `.next/standalone`, `.next/static`, `public/`, and a pre-installed global `wrangler@4.149.0` CLI (required by `/api/deploy` for Cloudflare Pages). Runs as non-root user `nextjs` (`uid 1001`) on `0.0.0.0:3000`.

### Files Created / Updated

| File | Purpose |
|---|---|
| `Dockerfile` | Multi-stage production build, non-root `nextjs` user, healthcheck |
| `.dockerignore` | Excludes `node_modules`, `.next`, `.git`, `.env*`, tests, and demo video |
| `docker-compose.yml` | Build args, runtime `.env` injection, port `3000:3000`, `unless-stopped` restart, log rotation |
| `next.config.ts` | Enables `output: "standalone"` and `serverExternalPackages: ["pdfkit"]` |

---

## 2. Prerequisites

- **Docker Engine** `24+` (or Docker Desktop)
- **Docker Compose v2** (`docker compose`)
- A populated `.env` file in the project root (never commit `.env` to Git)

---

## 3. Environment Variables

Next.js separates **build-time public variables** from **runtime server secrets**:

### Build-Time (`NEXT_PUBLIC_*`)

Inlined into browser JavaScript during `npm run build`:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `NEXT_PUBLIC_APP_URL` (e.g., `http://localhost:3000` or `https://your-domain.com`)

### Runtime Secrets (Injected via `--env-file .env` or `docker-compose.yml`)

Never baked into the Docker image:

- `GOOGLE_GENERATIVE_AI_API_KEY` (and optional `GOOGLE_GENERATIVE_AI_BACKUP1_API_KEY`..`BACKUP5`)
- `GEMINI_MODEL` (default: `gemini-3.5-flash`), `GEMINI_FALLBACK_MODEL` (default: `gemini-3.8-flash`)
- `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`
- `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` *(optional — fails open to Supabase)*
- `RESEND_API_KEY`, `CAREERS_ADMIN_EMAIL`, `CAREERS_FROM_EMAIL`, `CONTACT_ADMIN_EMAIL`, `CONTACT_FROM_EMAIL`
- `APP_URL`

---

## 4. Build & Run Locally

### Option A: Using Docker Compose (Recommended)

Docker Compose automatically reads `.env` for both `build.args` (`NEXT_PUBLIC_*`) and runtime `env_file`:

```bash
# Build and start in detached mode
docker compose up -d --build

# Check container status & health
docker compose ps
```

### Option B: Using Docker CLI Directly

Load public build args from `.env` when building, then pass `.env` at runtime:

```bash
# Build image
docker build \
  --build-arg NEXT_PUBLIC_SUPABASE_URL="https://your-project.supabase.co" \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY="your_supabase_anon_key" \
  --build-arg NEXT_PUBLIC_APP_URL="http://localhost:3000" \
  -t ansar-ai:latest .

# Run container
docker run -d \
  --name ansar-ai \
  --restart unless-stopped \
  -p 3000:3000 \
  --env-file .env \
  ansar-ai:latest
```

Open **`http://localhost:3000`** in your browser.

---

## 5. Common Operations

### View Container Logs

```bash
# Docker Compose
docker compose logs -f

# Docker CLI
docker logs -f ansar-ai
```

### Stop and Remove Containers

```bash
# Docker Compose
docker compose down

# Docker CLI
docker stop ansar-ai && docker rm ansar-ai
```

### Rebuild After Code Changes

```bash
# Docker Compose
docker compose up -d --build

# Clean rebuild without cache
docker compose build --no-cache && docker compose up -d
```

---

## 6. Deploying on AWS EC2 (Ubuntu)

### 1. Provision & Configure Security Group

- Launch an **Ubuntu 22.04 / 24.04 LTS** EC2 instance (recommended minimum: `t3.small` or `t3.medium` with 2 GB+ RAM for Next.js builds).
- In the EC2 **Security Group**, allow inbound:
  - **SSH** (`22`) from your IP
  - **Custom TCP** (`3000`) from `0.0.0.0/0` (or **HTTP `80` / HTTPS `443`** if placing Nginx / Caddy / ALB in front)

### 2. Install Docker & Docker Compose on Ubuntu

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
newgrp docker
```

### 3. Clone, Configure, and Start

```bash
git clone https://github.com/Abashansari/Chat2Deploy.git
cd Chat2Deploy

# Create .env with production values (set NEXT_PUBLIC_APP_URL and APP_URL to your EC2 public URL/domain)
nano .env

# Build and start
docker compose up -d --build
```

### 4. Verify Deployment

```bash
docker compose ps
docker compose logs --tail=50
curl -I http://localhost:3000/
```

Your application will be accessible at `http://<EC2-PUBLIC-IP>:3000` (and automatically restarts on reboot or failure via `restart: unless-stopped`).
