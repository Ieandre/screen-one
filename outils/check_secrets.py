"""Vérifie qu'aucun secret du .env n'apparaît dans les fichiers donnés. N'affiche jamais les valeurs.

Usage : python -I outils/check_secrets.py .env <fichier> [<fichier>…]

Cherche la clé TMDB, l'URL, l'hôte, le nom de domaine, l'utilisateur et le mot de passe de la source de test.
"""
import sys
import urllib.parse

env = dict(
    l.rstrip("\n").split("=", 1)
    for l in open(sys.argv[1], encoding="utf-8")
    if "=" in l and not l.startswith("#")
)
vals = [env.get(k, "").strip() for k in ("TMDB_API_KEY", "IPTV_URL", "IPTV_USER", "IPTV_PASS")]
host = urllib.parse.urlparse(vals[1]).hostname or ""
domain = host.split(".")[-2] if host.count(".") >= 1 else ""
needles = [v for v in vals + [host, domain] if v and len(v) >= 4]
bad = 0
for f in sys.argv[2:]:
    t = open(f, encoding="utf-8", errors="replace").read().lower()
    hits = [i for i, n in enumerate(needles) if n.lower() in t]
    if hits:
        bad += 1
        print("TROUVÉ dans", f, "(valeurs n°", hits, ")")
print("aucune fuite" if not bad else f"{bad} fichier(s) à corriger")
sys.exit(1 if bad else 0)
