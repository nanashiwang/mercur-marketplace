FROM oven/bun:1.3.8 AS builder

WORKDIR /app

COPY package.json turbo.json tsconfig.json tsconfig.base.json blocks.json .npmrc ./
COPY packages/api/package.json packages/api/package.json
COPY apps/admin/package.json apps/admin/package.json
COPY apps/vendor/package.json apps/vendor/package.json

RUN bun install

COPY . .

ARG MEDUSA_BACKEND_URL=http://localhost:9000
ARG MERCUR_VENDOR_URL=http://localhost:9000/seller

ENV NODE_ENV=production \
    MEDUSA_BACKEND_URL=${MEDUSA_BACKEND_URL} \
    MERCUR_VENDOR_URL=${MERCUR_VENDOR_URL} \
    STORE_CORS=${MEDUSA_BACKEND_URL} \
    ADMIN_CORS=${MEDUSA_BACKEND_URL} \
    VENDOR_CORS=${MEDUSA_BACKEND_URL} \
    AUTH_CORS=${MEDUSA_BACKEND_URL} \
    DATABASE_URL=postgres://mercur:mercur_password@postgres:5432/mercur \
    REDIS_URL=redis://redis:6379 \
    JWT_SECRET=build-secret \
    COOKIE_SECRET=build-secret \
    MEDUSA_WORKER_MODE=shared

RUN bun run build

FROM node:20-bookworm-slim AS runner

WORKDIR /app

ENV NODE_ENV=production \
    PORT=9000

COPY --from=builder /app/packages/api/.medusa/server ./.medusa/server
COPY --from=builder /app/apps ./apps

WORKDIR /app/.medusa/server
RUN npm install --omit=dev && npm cache clean --force

EXPOSE 9000

CMD ["sh", "-c", "npm run start -- -H 0.0.0.0 -p ${PORT:-9000}"]
