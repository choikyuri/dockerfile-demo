# Stage 1: deps (production deps만 준비)
FROM node:16-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# Stage 2: runtime
FROM node:16-alpine AS runtime
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# 비루트 사용자
RUN addgroup -g 1001 -S nodejs \
 && adduser -S appuser -u 1001 -G nodejs \
 && chown -R appuser:nodejs /app
USER appuser

EXPOSE 3000
CMD ["node", "server.js"]
