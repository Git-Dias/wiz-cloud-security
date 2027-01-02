# =============================================================
# LAB WIZ - DOCKERFILE INTENCIONALMENTE INVALIDO
# NAO USAR EM PRODUCAO.
#
# Nao compila de proposito: existe so para o "wizcli scan dir" do gate 1.
# Reune as CCRs que nao cabem no ../Dockerfile porque quebram o build,
# exigem outra imagem base ou sao incompativeis com "Last User Is 'root'".
# O gate 1 nao baixa os FROM deste arquivo.
# =============================================================

# [CCR] Dockerfile should not use a PHP image vulnerable to CVE-2026-109618 / CVE-2026-109619
FROM php:8.3.35-cli as base

# [CCR] Dockerfile should not install a PHP package version vulnerable to CVE-2026-109618 / CVE-2026-109619
RUN apt-get update && apt-get install -y php8.3-cli=8.3.35-1

# [CCR] Vulnerable OpenSSL Version (3.0.0 a 3.0.5)
RUN wget https://www.openssl.org/source/openssl-3.0.5.tar.gz

# [CCR] Same Alias In Different Froms ("base" de novo)
FROM fedora:40 as base

# [CCR] Run Using dnf Update
RUN dnf update -y

FROM centos:7 as legacy

# [CCR] Yum Update Enabled
RUN yum update -y

# [CCR] Image Version Using 'latest'
FROM alpine:latest as tools

# [CCR] PHP package vulneravel, na sintaxe do apk
RUN apk add php83=8.3.35-r0

# [CCR] Image Version Not Explicit
FROM node as frontend

WORKDIR /src
COPY package.json /src/

# [CCR] Dockerfile should disable lifecycle scripts during dependency installation
RUN npm install
RUN yarn install
RUN bun install

# [CCR] Install command without pinned version
RUN npm install lodash
RUN pnpm add lodash

# [CCR] COPY '--from' References Current FROM Alias
COPY --from=frontend /src/dist /src/public

# [CCR] Missing User Instruction (o ultimo stage nao tem USER)
FROM debian:12-slim

# [CCR] Copy With More Than Two Arguments Not Ending With Slash
COPY app.py requirements.txt /app

# [CCR] UNIX Ports Out Of Range
EXPOSE 70000

CMD ["sleep", "infinity"]
