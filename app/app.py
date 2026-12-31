from flask import Flask

app = Flask(__name__)


@app.route("/")
def index():
    return "wiz-demo-app"


@app.route("/healthz")
def healthz():
    return {"status": "ok"}
