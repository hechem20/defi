import requests
import math
from statistics import stdev, mean

def calculate_score_from_curve(history, change_percent):
    """
    history: liste de prix (float)
    change_percent: float (ex: 2.5 pour +2.5%)
    Retour: int score 0..100
    """
    # sécurité
    if not history or len(history) < 2:
        return 50

    # proteger contre prix nuls
    if max(history) == 0 or min(history) == 0:
        return 50

    # calcul des rendements (returns)
    returns = []
    for i in range(1, len(history)):
        prev = history[i-1]
        if prev == 0:
            returns.append(0.0)
        else:
            returns.append((history[i] - prev) / prev)

    avg_return = mean(returns) if returns else 0.0
    vol = stdev(returns) if len(returns) > 1 else 0.0

    # trend_factor : on veut un nombre entre -1 et 1
    # utiliser tanh pour caper automatiquement les extremes
    trend_factor = math.tanh(avg_return * 100)  # scale -> plus sensible aux petits retours

    # si vol élevé, réduire l'importance du trend
    if vol > 0:
        trend_factor = trend_factor * (1 / (1 + vol * 10))

    # change_percent -> normaliser (ex: 5% -> 0.5)
    change_factor = max(min(change_percent / 10.0, 1.0), -1.0)

    # combinaison (ajuster les poids si désiré)
    w_trend = 0.6
    w_change = 0.4

    combined = w_trend * trend_factor + w_change * change_factor

    # convert to 0..100, base 50 is neutral
    score = 50 + combined * 50  # combined in [-1,1] -> score in [0,100]
    score = int(max(0, min(100, round(score))))

    return score


def allocate_usdt(total_usdt, scores):
    """
    scores: dict symbol->score (0..100)
    retourne dict symbol->usd_amount
    """
    if not scores:
        return {}
    total_score = sum(scores.values())
    if total_score == 0:
        # répartir équitablement si tous les scores = 0
        n = len(scores)
        return {sym: total_usdt / n for sym in scores}

    allocation = {}
    for symbol, score in scores.items():
        percent = score / total_score
        allocation[symbol] = total_usdt * percent

    return allocation


# utilitaires coinGecko
_ids = {
    "BTC": "bitcoin",
    "ETH": "ethereum",
    "SOL": "solana"
}

def get_history(symbol):
    """
    retourne une liste de prix (float), prend jusqu'à 20 points récents
    """
    sym_id = _ids.get(symbol, symbol)
    url = f"https://api.coingecko.com/api/v3/coins/{sym_id}/market_chart"
    params = {"vs_currency": "usd", "days": 7, "interval": "hourly"}
    r = requests.get(url, params=params).json()
    prices = []
    if isinstance(r, dict) and "prices" in r:
        prices = [p[1] for p in r["prices"]]
    # garantie longueur minimale et valeurs non-nulles
    if not prices:
        return [1.0] * 20
    # réduire / étirer à 20 points
    return prices[:20]

def get_change(symbol):
    """
    retourne price_change_percentage_24h (float) ou 0.0
    """
    sym_id = _ids.get(symbol, symbol)
    url = "https://api.coingecko.com/api/v3/coins/markets"
    params = {"vs_currency": "usd", "ids": sym_id}
    r = requests.get(url, params=params).json()
    if isinstance(r, list) and len(r) > 0:
        return r[0].get("price_change_percentage_24h", 0.0)
    return 0.0
