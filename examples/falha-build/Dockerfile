# =============================================================
# LAB WIZ - DOCKERFILE INTENCIONALMENTE INSEGURO
# NAO USAR EM PRODUCAO.
#
# [CCR] = regra de Dockerfile do Wiz violada de proposito.
# As CCRs que quebram o build ou exigem outro FROM ficam em nao-compila/Dockerfile.
# =============================================================

# Base atual de proposito: uma imagem EOL soma centenas de CVEs e esconde o que importa.
# As [VULN] intencionais deste cenario ficam no requirements.txt
# [IaC] Tag mutavel, sem digest (@sha256:...)
FROM python:3.14-alpine

# [CCR] WORKDIR Path Not Absolute
WORKDIR build

# [IaC] apk sem --no-cache, instalando sudo
RUN apk add curl sudo

# [CCR] Dockerfile should not download or build a PHP release vulnerable to
#       CVE-2026-109618 / CVE-2026-109619 (corrigido em 8.3.36; aqui so baixa, nao compila)
RUN curl -fsSL https://www.php.net/distributions/php-8.3.35.tar.gz -o /tmp/php-8.3.35.tar.gz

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
