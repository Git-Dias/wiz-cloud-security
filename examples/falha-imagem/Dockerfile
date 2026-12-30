# LAB WIZ - INTENCIONALMENTE VULNERAVEL. NAO USAR EM PRODUCAO.
# Esperado: passa no gate 1 e bloqueia no gate 2.
FROM python:3.14-alpine

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Libs antigas fora do requirements.txt: so aparecem no scan da imagem final
RUN pip install --no-cache-dir Django==2.2.0 requests==2.19.1 urllib3==1.23

COPY app.py .

RUN adduser -D -u 10001 app
USER 10001

EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
