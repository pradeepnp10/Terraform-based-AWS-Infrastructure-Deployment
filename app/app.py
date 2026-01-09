from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "Terraform + AWS + DevOps Project Running!"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
