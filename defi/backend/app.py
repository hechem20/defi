from flask import Flask, request, jsonify
import requests
from score import calculate_score_from_curve, allocate_usdt, get_history, get_change
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# Endpoint pour calculer le score IA
@app.route("/score", methods=["POST"])
def score_endpoint():
    data = request.json
    history = data.get("history", [])
    change_percent = data.get("change_percent", 0.0)

    # utilise la fonction importée depuis score.py
    score = calculate_score_from_curve(history, change_percent)
    return jsonify({"score": score})

# Endpoint pour allocation IA
@app.route("/allocate", methods=["POST"])
def allocate_endpoint():
    data = request.json
    total_usdt = data.get("usdt", 0.0)
    cryptos = ["BTC", "ETH", "SOL"]

    scores = {}
    history_data = {}

    for sym in cryptos:
        history = get_history(sym)   # vraie courbe
        change = get_change(sym)     # vrai % change 24h

        score = calculate_score_from_curve(history, change)
        scores[sym] = score
        history_data[sym] = {"history": history, "change": change}

    allocation = allocate_usdt(total_usdt, scores)

    result = {}
    for sym in allocation:
        usd_amount = allocation[sym]
        history = history_data[sym]["history"]
        last_price = history[-1] if history and len(history) > 0 else 1.0

        # crypto amount = USD amount / prix actuel
        crypto_amount = usd_amount / last_price

        result[sym] = {
            "usdt": usd_amount,
            "crypto": crypto_amount,
            "score": scores[sym],
            "history": history_data[sym]["history"],
            "change": history_data[sym]["change"]
        }


    return jsonify({"allocation": result})

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
