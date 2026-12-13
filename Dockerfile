FROM node:24-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine AS runtime

# root le temps de mettre à jour les paquets système
USER root
RUN apk upgrade --no-cache

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/RIA-Collector-shop/browser /usr/share/nginx/html

# retour à un utilisateur sans privilèges
USER 101

EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]