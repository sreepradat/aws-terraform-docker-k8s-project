from flask import Flask
import socket

app = Flask(__name__)

@app.route('/')
def hello():
    hostname = socket.gethostname()
    return f"""
    <h1>Hello from Sai's Kubernetes Cluster!</h1>
    <p>Running inside pod: {hostname}</p>
    <p>Deployed via Terraform + Docker + k3s on AWS EC2</p>
    """

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)