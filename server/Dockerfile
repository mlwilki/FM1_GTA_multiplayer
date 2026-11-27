FROM node:22-alpine
WORKDIR /app
COPY server/relay.mjs ./server/relay.mjs
COPY site ./site
EXPOSE 8080/tcp
EXPOSE 18700/udp
CMD ["node", "server/relay.mjs"]
