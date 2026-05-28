# =========================
# Stage 1: Dependencies
# =========================
FROM node:24 AS deps

WORKDIR /app

COPY package*.json ./
RUN npm ci


# =========================
# Stage 2: Builder
# =========================
FROM deps AS builder

WORKDIR /app

COPY tsconfig.json ./
COPY src ./src

RUN npm run build


# =========================
# Stage 3: Development
# =========================
FROM deps AS development

WORKDIR /app

ENV NODE_ENV=development

COPY tsconfig.json ./
COPY src ./src

EXPOSE 3000

CMD ["npm", "run", "dev"]


# =========================
# Stage 4: Production
# =========================
FROM node:24-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/dist ./dist

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', res => process.exit(res.statusCode === 200 ? 0 : 1)).on('error', () => process.exit(1))"

CMD ["node", "dist/index.js"]