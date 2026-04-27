FROM node:20-alpine
WORKDIR /app
COPY src ./src
CMD ["node", "src/emitter.js"]
