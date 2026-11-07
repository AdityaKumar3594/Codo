FROM node:20

WORKDIR /app

# Ensure build tools exist for node-pty native compilation on ARM64 / x86_64
RUN apt-get update && apt-get install -y python3 make g++ && rm -rf /var/lib/apt/lists/*

COPY package*.json ./

RUN npm install

COPY ./services/terminal/package*.json ./services/terminal/
RUN cd services/terminal && npm install

COPY services/terminal ./services/terminal
COPY shared ./shared

WORKDIR /app/services/terminal

CMD ["npm", "start"]
