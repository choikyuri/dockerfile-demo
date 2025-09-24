FROM node:16-alpine
RUN apk upgrade --no-cache
WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force && rm -rf /tmp/*

COPY . .

RUN addgroup -g 1001 -S appgroup \
 && adduser -S appuser -u 1001 -G appgroup \
 && chown -R appuser:appgroup /app
USER appuser

# wget은 busybox로 기본 포함(알파인). curl 쓰려면 apk add curl 필요.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/health || exit 1

EXPOSE 3000
CMD ["node", "server.js"]
