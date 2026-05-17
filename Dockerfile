FROM node:18-alpine

ARG LISTEN_PORT=3456
ARG TUNNEL_PORT=3333
ARG TARGET_NAME=default
ENV LISTEN_PORT=${LISTEN_PORT}
ENV TUNNEL_PORT=${TUNNEL_PORT}
ENV TARGET_NAME=${TARGET_NAME}

RUN apk add --no-cache curl

WORKDIR /app
COPY package.json .
RUN npm install -g localtunnel

COPY server.js .
COPY entrypoint.sh .

RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]