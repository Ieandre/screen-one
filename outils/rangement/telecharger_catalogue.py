"""Télécharge le catalogue Xtream Codes (métadonnées seulement, aucun flux).
Usage : python -I telecharger_catalogue.py <.env> <dossier de sortie> [actions…]
Les identifiants ne sont jamais affichés."""
import json
import os
import sys
import time
import urllib.parse
import urllib.request

ENV, OUT = sys.argv[1:3]
ACTIONS = sys.argv[3:] or ["info", "get_live_categories", "get_live_streams", "get_vod_categories",
                            "get_series_categories", "get_vod_streams", "get_series"]
env = {}
for line in open(ENV, encoding="utf-8"):
    if "=" in line and not line.lstrip().startswith("#"):
        k, v = line.rstrip("\n").split("=", 1)
        env[k.strip()] = v.strip()
base = env["IPTV_URL"].rstrip("/")
if not base.startswith("http"):
    base = "http://" + base
user, pwd = env["IPTV_USER"], env["IPTV_PASS"]
SECRETS = [base, user, pwd]


def mask(text):
    for s in SECRETS:
        text = str(text).replace(s, "•••")
    return text


def get(action):
    q = {"username": user, "password": pwd}
    if action != "info":
        q["action"] = action
    url = base + "/player_api.php?" + urllib.parse.urlencode(q)
    req = urllib.request.Request(url, headers={"User-Agent": "ScreenOne-analyse/0.1", "Accept": "application/json"})
    t = time.time()
    with urllib.request.urlopen(req, timeout=180) as r:
        body = r.read()
        status = r.status
    return status, body, time.time() - t


for action in ACTIONS:
    try:
        status, body, dt = get(action)
    except Exception as e:  # noqa: BLE001
        print(f"{action}: ERREUR {mask(type(e).__name__)} {mask(e)}")
        continue
    path = os.path.join(OUT, action + ".json")
    with open(path, "wb") as f:
        f.write(body)
    try:
        data = json.loads(body)
    except ValueError:
        print(f"{action}: HTTP {status}, {len(body)} octets, réponse non JSON : {mask(body[:120])!r}")
        continue
    if action == "info":
        ui = data.get("user_info", {}) if isinstance(data, dict) else {}
        si = data.get("server_info", {}) if isinstance(data, dict) else {}
        exp = ui.get("exp_date")
        exp_txt = time.strftime("%Y-%m-%d", time.gmtime(int(exp))) if exp and str(exp).isdigit() else exp
        print(f"info: HTTP {status} · auth {ui.get('auth')} · statut {ui.get('status')} · expire {exp_txt} · "
              f"connexions {ui.get('active_cons')}/{ui.get('max_connections')} · formats {ui.get('allowed_output_formats')} · "
              f"fuseau {si.get('timezone')} · essai {ui.get('is_trial')}")
    else:
        n = len(data) if isinstance(data, (list, dict)) else "?"
        print(f"{action}: HTTP {status}, {len(body) / 1e6:.1f} Mo, {n} éléments, {dt:.1f} s")
