# =============================================================
# LAB WIZ - DOCKERFILE INTENCIONALMENTE INSEGURO
# NAO USAR EM PRODUCAO.
#
# [CCR] = regra de Dockerfile do Wiz violada de proposito.
# As CCRs que quebram o build ou exigem outro FROM ficam em nao-compila/Dockerfile.
# =============================================================

# [VULN + EOL] Node 14 (EOL abr/2023) sobre Debian 10 (EOL jun/2024)
#   O gate 1 escaneia a imagem de cada FROM, entao este stage soma findings
FROM node:14-buster AS frontend

# [CCR] WORKDIR Path Not Absolute
WORKDIR build

# [CCR] Install command without pinned version
# [CCR] Dockerfile should disable lifecycle scripts (sem --ignore-scripts)
RUN npm install -g lodash moment

# [VULN + EOL] Python 3.7 (EOL jun/2023) e imagem sem atualizacao desde 2023
#   -> CVEs de OS packages + "End of life components"
#   Variante completa (nao -slim): traz compiladores, headers e libs extras, com mais CVEs
# [IaC] Tag mutavel, sem digest (@sha256:...)
FROM python:3.7

# [IaC] apt sem --no-install-recommends, sem limpar cache, instalando sudo
RUN apt-get update && apt-get install -y curl sudo

# [CCR] Dockerfile should not download or build a PHP release vulnerable to
#       CVE-2026-109618 / CVE-2026-109619 (corrigido em 8.3.36; aqui so baixa, nao compila)
RUN curl -fsSL https://www.php.net/distributions/php-8.3.35.tar.gz -o /usr/src/php-8.3.35.tar.gz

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

# [CCR] Run Using Sudo
RUN sudo chown -R root:root /app

# [IaC] Porta SSH exposta
EXPOSE 22 5000

# [CCR] Last User Is 'root'
USER root

# [CCR] Multiple ENTRYPOINT Instructions Listed (so o ultimo vale)
ENTRYPOINT ["/bin/sh", "-c"]
ENTRYPOINT ["python"]

# [IaC] Sem HEALTHCHECK
CMD ["app.py"]
