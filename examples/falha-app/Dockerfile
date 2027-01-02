# LAB WIZ - INTENCIONALMENTE VULNERAVEL. NAO USAR EM PRODUCAO.
# Esperado: passa no gate 1 e bloqueia no gate 2.
# Por isso o FROM e o requirements.txt ficam limpos: o gate 1 escaneia os dois.
FROM python:3.14-alpine

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Libs antigas fora do requirements.txt: so aparecem no scan da imagem final.
# Nenhuma e dependencia do Flask/gunicorn, entao a aplicacao continua funcionando.
RUN pip install --no-cache-dir \
    Django==2.2.0 \
    GitPython==3.1.0 \
    PyJWT==1.5.0 \
    Pygments==2.5.1 \
    certifi==2018.4.16 \
    ecdsa==0.13 \
    httplib2==0.18.0 \
    idna==2.7 \
    oauthlib==3.1.0 \
    paramiko==2.4.0 \
    python-jose==3.3.0 \
    requests==2.19.1 \
    rsa==4.0 \
    sqlparse==0.2.4 \
    urllib3==1.23

# npm antigo copiado de outra imagem: o gate 1 so le FROM, nao COPY --from
COPY --from=node:14-alpine /usr/local/lib/node_modules /opt/legacy/node_modules

COPY app.py .

RUN adduser -D -u 10001 app
USER 10001

EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
