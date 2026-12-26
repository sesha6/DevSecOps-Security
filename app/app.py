import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.get("/")
def home():
    return jsonify(message="DevSecOps demo service", status="ok")

@app.get("/health")
def health():
    return jsonify(status="healthy"), 200


if __name__ == "__main__":
    host = os.getenv("APP_HOST", "127.0.0.1")
    port = int(os.getenv("APP_PORT", "8080"))

    app.run(host=host, port=port)

