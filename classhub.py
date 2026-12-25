from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "<h1>ClassHub tá vivo! 🚀</h1><p>Servidor rodando com sucesso.</p>"

if __name__ == "__main__":
    app.run(debug=True)
    #servidor de teste na primeira versão do site
