# The build workflow checks out the exact upstream commit into /canvix-src
# before invoking this Dockerfile. No mutable Git ref is used during build.
FROM node:22-bookworm-slim AS deps
WORKDIR /app
COPY canvix-src/package.json canvix-src/package-lock.json ./
COPY canvix-src/prisma/schema.prisma ./prisma/schema.prisma
COPY canvix-src/scripts/patch-prisma-wasm.mjs ./scripts/patch-prisma-wasm.mjs
RUN npm ci --no-audit --no-fund \
 && test -f src/generated/prisma/internal/class.ts \
 && grep -q 'WebAssembly.compile' src/generated/prisma/internal/class.ts

FROM node:22-bookworm-slim AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/src/generated ./src/generated
COPY canvix-src/ ./
ENV WORKERS_CI=
RUN npm run build \
 && test -f .next/standalone/server.js

FROM node:22-bookworm-slim AS runner
WORKDIR /app
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl dumb-init gosu gnupg postgresql-common \
 && install -d -m 0755 /usr/share/postgresql-common/pgdg \
 && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --batch --yes --dearmor -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg \
 && echo 'deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg] https://apt.postgresql.org/pub/repos/apt bookworm-pgdg main' > /etc/apt/sources.list.d/pgdg.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends postgresql-17 postgresql-client-17 \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 1001 canvix \
 && useradd --system --uid 1001 --gid canvix --home-dir /app --no-create-home canvix \
 && rm -rf /var/lib/postgresql/17/main /etc/postgresql/17/main

COPY --from=builder --chown=canvix:canvix /app/.next/standalone ./
COPY --chown=canvix:canvix canvix-src/prisma ./prisma
COPY --chown=canvix:canvix canvix-src/docker-entrypoint.sh ./upstream-entrypoint.sh
COPY --chown=canvix:canvix canvix/run.sh /usr/local/bin/canvix-run
RUN mkdir -p /opt/migrate \
 && cd /opt/migrate \
 && printf '%s\n' '{"name":"canvix-migrate","private":true,"overrides":{"@prisma/config":{"effect":"^3.22.1"}}}' > package.json \
 && npm install --no-audit --no-fund prisma@6.19.3 \
 && rm -f node_modules/@prisma/engines/libquery_engine-*.so.node \
 && chmod 0755 /usr/local/bin/canvix-run

ENV NODE_ENV=production \
    HOSTNAME=0.0.0.0 \
    PORT=3000 \
    PGDATA=/data/postgres/data
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
  CMD curl -fsS http://127.0.0.1:3000/api/health || exit 1
ENTRYPOINT ["/usr/bin/dumb-init", "--", "/usr/local/bin/canvix-run"]
