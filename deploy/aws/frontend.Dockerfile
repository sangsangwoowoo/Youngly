FROM node:20-alpine AS build

WORKDIR /app
COPY youngly-frontend/package.json youngly-frontend/package-lock.json ./
RUN npm ci
COPY youngly-frontend/ ./
RUN npm run build

FROM nginx:stable-alpine
COPY deploy/aws/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
