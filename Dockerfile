# syntax=docker/dockerfile:1
FROM node:22-alpine AS base
RUN apk update && apk upgrade --no-cache
WORKDIR /app
COPY package*.json ./

# Development dependencies for testing
FROM base AS test
RUN npm install
COPY . .
CMD ["npm", "test"]

# Production image
FROM base AS production
RUN npm uninstall -g npm && rm -rf /usr/local/lib/node_modules/npm /root/.npm /tmp/*
COPY app.js .
USER node
EXPOSE 3000
CMD ["node", "app.js"]
