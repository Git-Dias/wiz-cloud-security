# LAB WIZ - INTENCIONALMENTE VULNERAVEL. NAO USAR EM PRODUCAO.
# Esperado: passa no gate 1 e bloqueia no gate 2.
# Por isso o FROM e o requirements.txt ficam limpos: o gate 1 escaneia os dois.
FROM python:3.14-alpine

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Libs antigas fora do requirements.txt: so aparecem no scan da imagem final.
# Nenhuma e dependencia do Flask/gunicorn, entao a aplicacao continua funcionando.
#   waitress 2.1.1: 1 critical (CVE-2024-49768) e 2 high (CVE-2022-31015, CVE-2024-49769)
#   h11 0.14.0: 1 critical (CVE-2025-43859)
RUN pip install --no-cache-dir \
    h11==0.14.0 \
    waitress==2.1.1

COPY app.py .

RUN adduser -D -u 10001 app
USER 10001

EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
