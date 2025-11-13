# syntax=docker/dockerfile:1.7
# Imagem para build da aplicação web (Ionic/Angular)

FROM node:20-bookworm-slim

ENV CI=true \
    npm_config_fund=false \
    npm_config_audit=false

# Dependências básicas
RUN apt-get update && apt-get install -y --no-install-recommends \
      git ca-certificates openssh-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Cache de dependências
COPY package*.json ./
# Se você usar pnpm/yarn, adapte este comando
RUN npm ci

# Copia o restante do projeto
COPY . .

# Comando padrão (pode ser sobrescrito no docker compose)
CMD ["npm", "run", "build"]
