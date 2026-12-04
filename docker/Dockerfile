FROM node:22-alpine AS dependencies
WORKDIR /app

COPY package.json package-lock.json ./

# RUN npm ci --omit=dev && npm cache clean --force
Run npm install

FROM node:22-alpine AS runtime

ENV NODE_ENV=production

WORKDIR /app

COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node package.json ./
COPY --chown=node:node src ./src

# COPY . .

RUN npm install -g @angular/cli@22.3.0

USER node

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/health || exit 1

CMD ["ng", "serve", "--host", "0.0.0.0", "--port", "3000", "--disable-host-check"]
