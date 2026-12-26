FROM node:22-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN apk add python3
RUN npm ci

COPY . .
RUN npm run build

FROM node:22-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production

COPY --from=builder /app/package.json ./
COPY --from=builder /app/package-lock.json ./
COPY --from=builder --chown=node:node /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/node_modules ./node_modules

EXPOSE 3000

# Unprivileged user from the node image; owns .next so Next can write its cache.
USER node
ENTRYPOINT [ "npm", "run", "start" ]
