# Build Arguments
ARG NODE_VERSION=16.19.0

# Dependencies Stage
FROM node:${NODE_VERSION}-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# Builder Stage (있으면 빌드, 없으면 통과)
FROM node:${NODE_VERSION}-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build 2>/dev/null || echo "No build script"

# Production Stage
FROM node:${NODE_VERSION}-alpine AS production
LABEL maintainer="team@company.com"
LABEL description="Optimized Node.js application"

RUN apk add --no-cache dumb-init curl
WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/server.js ./
COPY --from=builder /app/package.json ./
# 필요하다면 빌드 결과물도 복사: COPY --from=builder /app/dist ./dist

RUN addgroup -g 1001 -S nodejs \
 && adduser -S nextjs -u 1001 -G nodejs \
 && chown -R nextjs:nodejs /app

USER nextjs

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -fsS http://localhost:3000/health || exit 1

EXPOSE 3000
ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "server.js"]
