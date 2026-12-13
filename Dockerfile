FROM node:24-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginx:alpine as runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=build /app/dist/RIA-Collector-shop/browser ./usr/share/nginx/html

USER nginx

EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]