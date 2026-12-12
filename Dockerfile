FROM node:24-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=build /app/dist/RIA-Collector-shop/browser ./usr/share/nginx/html

USER nginx

EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]

# ================== commande Docker ==================
# docker build -t ria-collector-shop .
# docker images 
# docker run -d -p 8080:80 --name ria-collector-shop-container ria-collector-shop
# docker stop ria-collector-shop-container
# docker rm ria-collector-shop-container
