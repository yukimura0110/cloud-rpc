FROM node:22-alpine

WORKDIR /app

ENV NODE_ENV=production \
    DATA_DIR=/app/data \
    PORT=3000

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force \
    && apk add --no-cache su-exec

COPY bot.js ./
COPY public ./public

RUN mkdir -p /app/data && chown -R node:node /app

EXPOSE 3000

# Fix ownership of mounted volume data (Railway/Docker volumes are root-owned),
# then drop privileges and run the app as the unprivileged "node" user.
CMD ["sh", "-c", "chown -R node:node /app/data && exec su-exec node node bot.js"]
