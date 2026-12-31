# =============================================================
# LAB WIZ - DOCKERFILE INTENCIONALMENTE INSEGURO
# NAO USAR EM PRODUCAO.
# =============================================================

# [VULN + EOL] Node 14 (EOL abr/2023) sobre Debian 10 (EOL jun/2024)
#   O gate 1 escaneia a imagem de cada FROM, entao este stage soma findings
FROM node:14-buster AS frontend

# [VULN + EOL] Python 3.7 (EOL jun/2023) e imagem sem atualizacao desde 2023
#   -> CVEs de OS packages + "End of life components"
#   Variante completa (nao -slim): traz compiladores, headers e libs extras, com mais CVEs
# [IaC] Tag mutavel, sem digest (@sha256:...)
FROM python:3.7

# [IaC] apt sem --no-install-recommends, sem limpar cache, instalando sudo
RUN apt-get update && apt-get install -y curl sudo

# [VULN] Runtime Node EOL e as dependencias antigas embutidas no npm
COPY --from=frontend /usr/local/bin/node /usr/local/bin/node
COPY --from=frontend /usr/local/lib/node_modules /usr/local/lib/node_modules

WORKDIR /app

# [IaC] ADD em vez de COPY
ADD requirements.txt /app/requirements.txt

# [VULN] Bibliotecas Python com CVEs conhecidos (ver requirements.txt)
RUN pip install -r requirements.txt

ADD . /app

# [IaC] Permissao 777
RUN chmod -R 777 /app

# [IaC] Porta SSH exposta
EXPOSE 22 5000

# [IaC / sua CCR] Rodando como root de forma explicita
USER root

# [IaC] Sem HEALTHCHECK
CMD ["python", "app.py"]
