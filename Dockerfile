# syntax=docker/dockerfile:1

# ==============================================================================
# Stage 1: Dependencies
# Installs exact dependencies from package-lock.json with optimal layer caching
# ==============================================================================
FROM node:22-alpine AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm install

# ==============================================================================
# Stage 2: Builder
# Builds the Next.js standalone production bundle
# ==============================================================================
FROM node:22-alpine AS builder
RUN apk add --no-cache libc6-compat
WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Public client-side environment variables needed at Next.js build time.
# Pass via --build-arg (never hardcode secrets here).
ARG NEXT_PUBLIC_SUPABASE_URL=""
ARG NEXT_PUBLIC_SUPABASE_ANON_KEY=""
ARG NEXT_PUBLIC_APP_URL="http://localhost:3000"

ENV NEXT_PUBLIC_SUPABASE_URL=$NEXT_PUBLIC_SUPABASE_URL
ENV NEXT_PUBLIC_SUPABASE_ANON_KEY=$NEXT_PUBLIC_SUPABASE_ANON_KEY
ENV NEXT_PUBLIC_APP_URL=$NEXT_PUBLIC_APP_URL
ENV NEXT_TELEMETRY_DISABLED=1

RUN npm run build

# ==============================================================================
# Stage 3: Production Runner
# Minimal, non-root runtime image with standalone server + Wrangler CLI
# ==============================================================================
FROM node:22-alpine AS runner
RUN apk add --no-cache libc6-compat
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Install Wrangler CLI globally so /api/deploy (`npx wrangler pages ...`)
# runs offline from the local binary without downloading at runtime.
RUN npm install -g wrangler@4.149.0 && npm cache clean --force

# Create non-root user and group
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

# Copy public assets and Next.js standalone output with proper ownership
COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Ensure writable npm/wrangler cache and temp dirs for non-root user
RUN mkdir -p /home/nextjs/.npm /home/nextjs/.config /app/.wrangler/tmp && \
    chown -R nextjs:nodejs /home/nextjs /app/.wrangler

USER nextjs

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:3000/').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["node", "server.js"]
