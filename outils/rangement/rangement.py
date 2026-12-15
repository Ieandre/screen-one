"""Prototype du rangement automatique, appliqué à une vraie liste Xtream Codes.

Étapes : catégorie -> pays ou région + genre ; nom -> préfixe, qualité, secours, match annoncé ;
regroupement des versions ; genre (dictionnaire maison, puis catégorie, puis iptv-org) ; sous-groupes ;
événements ; TNT. Écrit catalog.json (pays détaillés pour les maquettes) et un rapport local.

Usage : python -I rangement.py <dossier xc> <iptv-org channels.json> <dictionnaire.txt> <sortie catalog.json> <rapport.txt>
                              [--riches <direct.json de la maquette>]
Voir LISEZMOI.md. Les sorties contiennent les noms de la liste : les écrire dans donnees-locales/ (exclu de git).
"""
import collections
import datetime as dt
import difflib
import json
import os
import re
import sys
import unicodedata

XC, IOJ, DICT, OUT, REPORT = sys.argv[1:6]
DIRECTJ = sys.argv[sys.argv.index("--riches") + 1] if "--riches" in sys.argv else None
cats = json.load(open(os.path.join(XC, "get_live_categories.json"), encoding="utf-8"))
streams = json.load(open(os.path.join(XC, "get_live_streams.json"), encoding="utf-8"))
iptv = json.load(open(IOJ, encoding="utf-8"))
rich_names = {c["name"] for c in json.load(open(DIRECTJ, encoding="utf-8"))["channels"]} if DIRECTJ else set()
log = []

GENRES = [("gen", "Généralistes"), ("info", "Info"), ("sport", "Sport"), ("cine", "Cinéma"), ("series", "Séries"),
          ("kids", "Jeunesse"), ("docs", "Documentaires"), ("music", "Musique"), ("ent", "Divertissement"),
          ("reg", "Régions"), ("event", "Événements"), ("h24", "24/7"), ("other", "Autres"), ("adult", "Adultes")]
GENRE_NAME = dict(GENRES)
DETAILED = ["FR", "INT", "BE", "CH", "QC", "BR"]
TODAY = dt.date(2026, 12, 7)            # jour de la maquette (lundi 7 décembre), lecture de la liste le même jour
LOCAL_UTC = 60                          # Paris en hiver : UTC+1
SERVER_UTC = 0                          # fuseau annoncé par le serveur (server_info.timezone = UTC)
US_UTC = -300                           # heure de l'Est américain


def strip_accents(s):
    return "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c))


def simple(s):
    return strip_accents(s.replace("’", "'")).lower().strip()


def norm(s):
    return re.sub(r"[^a-z0-9]", "", simple(s.replace("+", " plus ").replace("&", " et ")))


# ---------------------------------------------------------------- dictionnaire maison (repris des définitions de la maquette)
DEFS = open(DICT, encoding="utf-8").read()
house = {}
section = None
for line in DEFS.strip().splitlines():
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    if line.startswith("["):
        section = line[1:-1].split()
        continue
    name, _, rest = line.partition("|")
    tok = rest.split()
    d = {"name": name.strip(), "country": section[0], "genre": section[1], "tnt": 0, "logo": "", "dict": "-dict" not in tok}
    for t in tok:
        if t.startswith("#"):
            d["tnt"] = int(t[1:])
        elif t.startswith("@"):
            d["logo"] = t[1:]
    if d["dict"]:
        house[(d["country"], norm(d["name"]))] = d
# Variantes d'écriture relevées dans la vraie liste -> nom du dictionnaire
ALIASES = {
    "FR": {"13emerue": "13e Rue", "13emeruee": "13e Rue", "nationalgeo": "National Geographic", "rmcsports1": "RMC Sport 1",
           "rmcsports2": "RMC Sport 2", "rmcsports3": "RMC Sport 3", "rmcsports4": "RMC Sport 4", "canalplus360": "Canal+ Sport 360",
           "canalpluscinema": "Canal+ Cinéma(s)", "franceinfo": "franceinfo", "bfmtv": "BFMTV", "tv5monde": "TV5Monde",
           "euronewsfrench": "Euronews", "i24news": "i24NEWS", "lcp100": "LCP", "piwiplus": "Piwi+", "cineplusoocs": "Ciné+ OCS",
           "ocsgeants": "OCS Géants", "sciencetvie": "Science & Vie TV", "toutelhistoire": "Toute l'Histoire", "ushuaiatv": "Ushuaïa TV",
           "ushuaia": "Ushuaïa TV", "comedieplus": "Comédie+", "nickelodeon": "Nickelodeon", "nickelodeonjunior": "Nickelodeon Junior",
           "nickelodeonteen": "Nickelodeon Teen", "planeteplus": "Planète+", "planetepluscrime": "Planète+ Crime",
           "planeteplusaventure": "Planète+ Aventure", "rmcdecouverte": "RMC Découverte", "mtvfrance": "MTV", "scifi": "Syfy",
           "tf1seriesfilm": "TF1 Séries Films", "tcmcinema": "TCM Cinéma", "lequipe": "L’Équipe", "publicsenat": "Public Sénat"},
    "GB": {"bbc1": "BBC One", "bbc2": "BBC Two", "bbctwoengland": "BBC Two", "bbc3": "BBC Three", "bbc3cbbc": "BBC Three",
           "bbc4": "BBC Four", "bbc4cbeebies": "BBC Four", "itv": "ITV1", "dave": "U&Dave", "drama": "U&Drama",
           "yesterday": "U&Yesterday", "gold": "U&Gold", "alibi": "U&Alibi", "w": "U&W", "tntsport1": "TNT Sports 1",
           "tntsport2": "TNT Sports 2", "tntsport3": "TNT Sports 3", "tntsport4": "TNT Sports 4",
           "skysportsnflaction": "Sky Sports Action", "racinguk": "Racing TV", "natgeo": "National Geographic",
           "natgeographic": "National Geographic"},
    "DE": {"pro7": "ProSieben", "pro7maxx": "ProSieben MAXX", "rtl2": "RTLZWEI", "rtlii": "RTLZWEI", "rtliizwei": "RTLZWEI",
           "natgeo": "National Geographic", "brfernsehensud": "BR Fernsehen", "mdr": "MDR Fernsehen", "ndr": "NDR Fernsehen",
           "rbbberlin": "rbb Fernsehen", "swr": "SWR Fernsehen", "wdr": "WDR Fernsehen"},
    "IT": {"20": "20 Mediaset", "la5mediaset": "La5", "mediasetiris": "Iris", "skyseries": "Sky Serie", "discoveryk2": "K2",
           "discoveryrealtime": "Real Time"},
    "ES": {"atresseries": "Atreseries", "factoriadeficcion": "FDF", "canal24horas": "24 Horas", "clantve": "Clan",
           "canalodisea": "Odisea", "natgeo": "National Geographic", "natgeographic": "National Geographic",
           "canalsura": "Canal Sur", "canalsurandalucia": "Canal Sur", "tvgalicia": "TVG", "tv3cat": "TV3",
           "paramountchannel": "Paramount Network"},
    "PT": {"star": "Star Channel", "canalpanda": "Panda", "discovery": "Discovery Channel", "natgeo": "National Geographic",
           "rtpnoticias": "RTP3"},
    "NL": {"veronicadisneyxd": "Veronica", "npopolitieknieuws": "NPO Politiek en Nieuws", "historychannel": "History",
           "natgeo": "National Geographic"},
    "SE": {"natgeo": "National Geographic"},
    "NO": {"tv2": "TV 2 Direkte", "tv2norge": "TV 2 Direkte", "tv2sportpremium1": "TV 2 Sport Premium",
           "tv2nyhetskanalen": "TV 2 Nyheter", "natgeo": "National Geographic"},
    "PL": {"hbo1": "HBO", "tvnfabula": "TVN Fabuła", "discovery": "Discovery Channel", "animalplane": "Animal Planet"},
    "GR": {"ept1": "ERT1", "ept2": "ERT2", "ept3": "ERT3", "eptnews": "ERT News", "openbeyond": "Open",
           "novasport1": "Novasports 1", "novasport2": "Novasports 2", "novasport3": "Novasports 3", "novasport4": "Novasports 4",
           "novasport5": "Novasports 5", "novasport6": "Novasports 6", "novasportprime": "Novasports Prime",
           "novasportnews": "Novasports News"},
    "TR": {"nowtv": "NOW", "foxtv": "NOW", "trtsporyildiz": "TRT Spor Yıldız", "discovery": "Discovery Channel",
           "natgeo": "National Geographic"},
    "BR": {"globorj": "Globo", "bandsp": "Band", "sportv1": "SporTV", "premiereclubes": "Premiere",
           "universalchannel": "Universal TV", "historychannel": "History", "viva": "Canal Viva", "bandnews": "BandNews TV"},
    "US": {"abc07wabcnewyork": "ABC", "cbs02wcbsnewyork": "CBS", "nbc04wnbcnewyork": "NBC", "fox05wnywnewyork": "FOX",
           "pbs13wnetnewyork": "PBS", "cw11pixwpixnewyork": "The CW", "foxbusiness": "Fox Business Network",
           "bloomberg": "Bloomberg TV", "cspan1": "C-SPAN", "hboeast": "HBO", "hbocomedyeast": "HBO Comedy",
           "hbosignatureeast": "HBO Signature", "cinemaxeast": "Cinemax", "showtimeeast": "Showtime", "starzeast": "Starz",
           "mgmpluseast": "MGM+", "fxxeast": "FXX", "tnteast": "TNT", "tbseast": "TBS", "syfyeast": "Syfy",
           "nickelodeoneast": "Nickelodeon", "nickjreast": "Nick Jr.", "cartoonnetworkeast": "Cartoon Network",
           "disneyjunioreast": "Disney Junior", "discoverychanneleast": "Discovery Channel",
           "smithsonianchanneleast": "Smithsonian Channel", "idinvestigationdiscovery": "Investigation Discovery",
           "hgtveast": "HGTV", "tlceast": "TLC", "bravoeast": "Bravo", "freeformeast": "Freeform", "eentertainmenteast": "E!",
           "comedycentraleast": "Comedy Central"},
    "CA": {"cbctelevision": "CBC", "cbctoronto": "CBC", "cbctorontoon": "CBC", "ctvtoronto": "CTV", "globaltoronto": "Global",
           "citytoronto": "Citytv", "cp24news": "CP24", "ytveast": "YTV", "discoverycanada": "Discovery Channel",
           "historychannel": "History"},
}
DISPLAY_FIX = {"Tele": "Télé", "Television": "Télévision", "Meteo": "Météo", "Decouverte": "Découverte", "Cinema": "Cinéma",
               "Serie": "Série", "Series": "Séries", "Premiere": "Première", "Ecran": "Écran", "Equipe": "Équipe",
               "Evenement": "Événement", "Evenements": "Événements", "Histoire": "Histoire"}

# ---------------------------------------------------------------- iptv-org (domaine public)
io_id = {c["id"].lower(): c for c in iptv}
io_name = collections.defaultdict(list)
for c in iptv:
    for n in [c["name"]] + (c.get("alt_names") or []):
        io_name[norm(n)].append(c)
IO_CC = {"FR": "FR", "BE": "BE", "CH": "CH", "QC": "CA", "BR": "BR", "ES": "ES", "DE": "DE", "IT": "IT", "PT": "PT", "GB": "UK",
         "US": "US", "NL": "NL", "CA": "CA", "MX": "MX", "AR": "AR"}
IO_GENRE = {"general": "gen", "news": "info", "legislative": "info", "business": "info", "weather": "info", "sports": "sport",
            "movies": "cine", "classic": "cine", "series": "series", "kids": "kids", "animation": "kids", "family": "kids",
            "documentary": "docs", "science": "docs", "travel": "docs", "outdoor": "docs", "education": "docs", "music": "music",
            "entertainment": "ent", "comedy": "ent", "lifestyle": "ent", "cooking": "ent", "culture": "ent", "auto": "ent",
            "religious": "other", "shop": "other", "relax": "other", "public": "gen", "xxx": "adult"}

# ---------------------------------------------------------------- pays et régions lus dans le nom des catégories
CONT = {"EU": "Europe", "AM": "Amériques", "AR": "Monde arabe", "AF": "Afrique", "AS": "Asie et Océanie", "INT": "International"}
COUNTRY_WORDS = [  # (mot dans la catégorie, code, nom, continent) — l'ordre compte (le plus précis d'abord)
    ("CANADA FRANÇAIS", "QC", "Québec", "AM"), ("CANADA", "CA", "Canada anglais", "AM"), ("USA", "US", "États-Unis", "AM"),
    ("FRANCE", "FR", "France", "EU"), ("SPAIN", "ES", "Espagne", "EU"), ("GERMANY", "DE", "Allemagne", "EU"),
    ("PORTUGAL", "PT", "Portugal", "EU"), ("NETHERLANDS", "NL", "Pays-Bas", "EU"), ("ITALY", "IT", "Italie", "EU"),
    ("MALTA", "MT", "Malte", "EU"), ("UKRAINE", "UA", "Ukraine", "EU"), ("UK", "GB", "Royaume-Uni", "EU"), ("IRELAND", "IE", "Irlande", "EU"),
    ("AUSTRIA", "AT", "Autriche", "EU"), ("BELGIUM", "BE", "Belgique", "EU"), ("SWEDEN", "SE", "Suède", "EU"),
    ("DENMARK", "DK", "Danemark", "EU"), ("FINLAND", "FI", "Finlande", "EU"), ("NORWAY", "NO", "Norvège", "EU"),
    ("POLAND", "PL", "Pologne", "EU"), ("ICELAND", "IS", "Islande", "EU"), ("SWITZERLAND", "CH", "Suisse", "EU"),
    ("ROMANIA", "RO", "Roumanie", "EU"), ("HUNGARY", "HU", "Hongrie", "EU"), ("BULGARIA", "BG", "Bulgarie", "EU"),
    ("GREECE", "GR", "Grèce", "EU"), ("CYPRUS", "CY", "Chypre", "EU"), ("RUSSIA", "RU", "Russie", "EU"),
    ("CZECH", "CZ", "Tchéquie", "EU"), ("LITHUANIA", "LT", "Lituanie", "EU"),
    ("LATVIA", "LV", "Lettonie", "EU"), ("SLOVAKIA", "SK", "Slovaquie", "EU"), ("GEORGIA", "GE", "Géorgie", "EU"),
    ("ALBANIA", "AL", "Albanie", "EU"), ("EXYU", "YU", "Ex-Yougoslavie", "EU"), ("TURK", "TR", "Turquie", "EU"),
    ("KURDISH", "KU", "Kurdistan", "EU"), ("EZIDXAN", "KU", "Kurdistan", "EU"), ("AZERBAIJAN", "AZ", "Azerbaïdjan", "EU"),
    ("ARMENIA", "AM", "Arménie", "EU"), ("ESTONIA", "EE", "Estonie", "EU"), ("SCANDINAVE", "SC", "Scandinavie", "EU"),
    ("LATINO", "LA", "Amérique latine", "AM"), ("MEXICO", "MX", "Mexique", "AM"), ("CARIBBEAN", "CB", "Caraïbes", "AM"),
    ("SURINAME", "SR", "Suriname", "AM"), ("PANAMA", "PA", "Panama", "AM"), ("ARGENTINA", "AR", "Argentine", "AM"),
    ("BOLIVIA", "BO", "Bolivie", "AM"), ("BRAZIL", "BR", "Brésil", "AM"), ("CHILE", "CL", "Chili", "AM"),
    ("COLOMBIA", "CO", "Colombie", "AM"), ("ECUADOR", "EC", "Équateur", "AM"), ("EL SALVADOR", "SV", "Salvador", "AM"),
    ("COSTA RICA", "CR", "Costa Rica", "AM"), ("HONDURAS", "HN", "Honduras", "AM"), ("PARAGUAY", "PY", "Paraguay", "AM"),
    ("PERU", "PE", "Pérou", "AM"), ("URUGUAY", "UY", "Uruguay", "AM"), ("VENEZUELA", "VE", "Venezuela", "AM"),
    ("HAITI", "HT", "Haïti", "AM"), ("DOMINICAN", "DO", "République dominicaine", "AM"),
    ("INDIA", "IN", "Inde", "AS"), ("PAKISTAN", "PK", "Pakistan", "AS"), ("IRAN", "IR", "Iran", "AS"), ("ISRA", "IL", "Israël", "AS"),
    ("AFGHANISTAN", "AF", "Afghanistan", "AS"), ("KAZAKHSTAN", "KZ", "Kazakhstan", "AS"), ("AUSTRALIA", "AU", "Australie", "AS"),
    ("JAPAN", "JP", "Japon", "AS"), ("INDONESIA", "ID", "Indonésie", "AS"), ("MALAYSIA", "MY", "Malaisie", "AS"),
    ("BANGLADESH", "BD", "Bangladesh", "AS"), ("PHILIPPINE", "PH", "Philippines", "AS"), ("SRI LANKA", "LK", "Sri Lanka", "AS"),
    ("VIETNAM", "VN", "Vietnam", "AS"), ("SINGAPORE", "SG", "Singapour", "AS"), ("KOREA", "KR", "Corée du Sud", "AS"),
    ("THAILLAND", "TH", "Thaïlande", "AS"), ("CHINA", "CN", "Chine", "AS"), ("TAIWAN", "TW", "Taïwan", "AS"),
    ("CAMBODIA", "KH", "Cambodge", "AS"), ("NEW ZEALAND", "NZ", "Nouvelle-Zélande", "AS"),
    ("MOROCCO", "MA", "Maroc", "AR"), ("ALGERIA", "DZ", "Algérie", "AR"), ("TUNISIA", "TN", "Tunisie", "AR"),
    ("MAURITANIA", "MR", "Mauritanie", "AR"), ("LIBYA", "LY", "Libye", "AR"), ("EGYPT", "EG", "Égypte", "AR"),
    ("SUDAN", "SD", "Soudan", "AR"), ("PALESTINE", "PS", "Palestine", "AR"), ("LEBANON", "LB", "Liban", "AR"),
    ("SYRIA", "SY", "Syrie", "AR"), ("JORDAN", "JO", "Jordanie", "AR"), ("IRAQ", "IQ", "Irak", "AR"),
    ("SAUDI", "SA", "Arabie saoudite", "AR"), ("KUWAIT", "KW", "Koweït", "AR"), ("BAHRAIN", "BH", "Bahreïn", "AR"),
    ("OMAN", "OM", "Oman", "AR"), ("EMIRATES", "AE", "Émirats arabes unis", "AR"), ("QATAR", "QA", "Qatar", "AR"),
    ("YEMEN", "YE", "Yémen", "AR"),
    ("SENEGAL", "SN", "Sénégal", "AF"), ("SOMALIA", "SO", "Somalie", "AF"), ("CAMEROON", "CM", "Cameroun", "AF"),
    ("GHANA", "GH", "Ghana", "AF"), ("ETHIOPIA", "ET", "Éthiopie", "AF"), ("KENYA", "KE", "Kenya", "AF"),
    ("CONGO", "CG", "Congo", "AF"), ("NIGERIA", "NG", "Nigeria", "AF"), ("UGANDA", "UG", "Ouganda", "AF"),
]
LANG_247 = {"FRENCH": "FR", "ENGLISH": "US", "GERMANY": "DE", "ARABE": "ARB", "PORTUGAL": "PT", "CHINA": "CN", "GREECE": "GR",
            "SPAIN": "ES", "MALASIA": "MY", "TURKEY": "TR", "INDIA": "IN"}
REGIONS = {"ARB": ("Monde arabe", "AR"), "AFR": ("Afrique (autres)", "AF"), "INT": ("International", "INT")}
COUNTRY = {code: (name, cont) for _, code, name, cont in COUNTRY_WORDS}
COUNTRY.update({k: v for k, v in REGIONS.items()})

GENRE_KW = [  # (expression sur le reste du nom de catégorie, genre) — tolère les fautes relevées
    (r"ON DEMAND", "h24"), (r"ADULT", "adult"),
    (r"PPV|EVENT|FIXTURE", "event"),
    (r"REGIONAL|LOCAL|DOM TOM", "reg"),
    (r"GENERAL|GENERALE|GERAL|GJENERAL|ULUSAL|ΓΕΝΙΚΑ|^$", "gen"),
    (r"NEWS|INFORMATION|HABER|LAJME", "info"),
    (r"DOCU|DOKUMENT|BELGESEL", "docs"),
    (r"KIDS|ENFANT|INFANTIL|COCUK|FEMIJET|ΠΑΙΔ", "kids"),
    (r"CINEMA|FILMA|SINEMA|ΚΙΝΗΜ|MOVIE", "cine"),
    (r"MUSI|MUZI|ΡΑΔΙΟ", "music"),
    (r"\bENT[A-Z]*|DIVERTISSEMENT|ENTRETENIMENTO|ΨΥΧΑΓ|DIGER", "ent"),
    (r"SPORT|SPOR\b|DESPORTO|ΑΘΛΗΤ|FOOTBALL|CRICKET|HOCKEY|HANDBOLL|INNEBANDY|DART|F1|UFC|UEFA|OLYMPIC|EUROLEAGUE|FIFA|"
     r"NFL|NBA|MLB|MLS|NHL|NCAA|WHL|OHL|QMJHL|MILB|BTN|EFL|EPL|LALIGA|LCAMPEONES|SERIE [AB]|DAZN|LIGUE\+|TENNIS|"
     r"MAX|PRIME|DISNEY|PEACOCK|ESPN|FLO|VICTORY|TRILLER|FANDUEL|DIRTVISION|PARAMOUNT|VIAPLAY|PLAY\+|SVTPLAY|ETTAN|"
     r"EXPRESSEN|FANSEAT|MAGENTA|DYN|SPORTTOTAL|MYTEAMTV|MYSPORTS|BLUE SPORT|SKY", "sport"),
    (r"ISLAM|CHRISTIAN|DINI", "other"), (r"CHRISTMAS|RAMADAN", "other"),
]


def parse_category(name):
    raw = name.strip()
    if re.match(r"^Acc?ou?nt Information", raw, re.I):
        return {"junk": True}
    head, _, rest = raw.partition("|")
    head, rest = head.strip().upper(), rest.strip()
    up = strip_accents(rest.upper()) if not re.search(r"[Α-Ω]", rest) else rest.upper()
    code = None
    if head == "XX":
        return {"code": "INT", "genre": "adult", "sub": ""}
    if head == "24/7":
        return {"code": LANG_247.get(up, "INT"), "genre": "h24", "sub": ""}
    if head in ("VIP", "BAB"):
        if re.search(r"SHAHID|AR CINEMA|RAMADAN", up):
            code = "ARB"
        else:
            code = "INT"
    left = up
    if not code:
        for word, c, _, _ in COUNTRY_WORDS:
            w = strip_accents(word)
            if re.search(r"(^|\s)" + re.escape(w) + r"(\s|$)", up) or up.startswith(w):
                code = c
                left = re.sub(re.escape(w), "", up, count=1).strip()
                break
    if not code:
        code = {"AR": "ARB", "AF": "AFR"}.get(head, "INT")
    left = left.replace("SPORTS/EVENTS", "SPORTS EVENTS")
    genre = ""
    for rx, g in GENRE_KW:
        if re.search(rx, left):
            genre = g
            break
    if code == "INT" and genre in ("", "gen"):
        genre = "sport"
    sub = ""
    if code == "INT" and head == "VIP":
        sub = {"FIFA PLUS": "FIFA+", "FOOTBALL PPV": "Football", "LATIN SPORT PPV": "Sport latino", "ASIAN SPORT PPV": "Sport asiatique",
               "UEFA PPV": "UEFA", "PPV-SPORT EVENTS": "Multisport", "UFC PPV": "UFC", "EUROLEAGUE": "EuroLeague",
               "OLYMPICS": "Jeux olympiques", "F1 AND MOTOGP": "F1 et MotoGP", "CHRISTMAS": "Noël"}.get(up, "")
    return {"code": code, "genre": genre, "sub": sub, "eventish": bool(re.search(r"PPV|EVENT|FIXTURE|DAZN|MAX|PRIME|DISNEY|LIGUE\+|"
                                                                            r"TENNIS|BLUE SPORT|SKY|PEACOCK|ESPN|FLO|PARAMOUNT|"
                                                                            r"VIAPLAY|CANAL\+ SPORTS|LIVE", left)) or head == "VIP"}


catinfo = {c["category_id"]: dict(parse_category(c["category_name"]), name=c["category_name"].strip()) for c in cats}

# ---------------------------------------------------------------- noms de chaînes
SEP_RX = re.compile(r"^\s*\W*[✦●★◆•#=─━▬*~_]{2,}|✦●✦")
PREFIX_RX = re.compile(r"^\s*\|?\s*([A-Z0-9][A-Z0-9/+\-]{1,7})\s*[|:]\s*")
BRACKET_RX = re.compile(r"\s*\[([^\]]*\b(?:vs?\.?|x|@)\b[^\]]*|[^\]]*\d{4}-\d{2}-\d{2}[^\]]*|[^\]]*\d{1,2}(?::\d{2})?\s*(?:am|pm)[^\]]*)\]", re.I)
PREFIX2_RX = re.compile(r"^\s*\((FR|EN|AR|ES|PT)\)\s*|^\s*([A-Za-z]{2,6}-[A-Za-z]{2,8})\s*\|\s*")
TAG_RX = re.compile(r"\s*[\[(]\s*(NO EVENTS?|BK\d*|BACK-?UP|EVENT ONLY|LIVE ONLY|VIP|KM)\s*[\])]|\s*-\s*\(?\s*(EVENT ONLY|LIVE ONLY)\s*\)?", re.I)
QUAL_RX = [(r"\b(4K|UHD)\b", "4K"), (r"\b(FHD|FULL ?HD|1080[PI]?)\b", "FHD"), (r"\b(HEVC|H\.?265)\b", "HEVC"),
           (r"\b(HD|720P)\b", "HD"), (r"\bSD\b", "SD")]
NOISE_RX = re.compile(r"\b(50 ?FPS|60 ?FPS|RAW|LQ|H\.?264)\b", re.I)
ORDER = ["4K", "FHD", "HD", "HEVC", "SD", "Standard", "Secours"]
SMALL = {"de", "du", "des", "la", "le", "les", "et", "en", "d", "l", "a", "do", "da", "dos", "e"}
ACRO = {"TV", "HD", "BFM", "RMC", "OCS", "MTV", "NRJ", "RTL", "KTO", "IDF1", "TV5", "M6", "W9", "NBA", "NFL", "NHL", "PPV", "BBC", "CNN",
        "LCI", "LCP", "TMC", "TFX", "CGTN", "RT", "AB1", "AB3", "TV8", "TVM3", "TLC", "HGTV", "AMC", "TNT", "TBS", "TCM", "GNT", "PFC",
        "FFF", "UFC", "UEFA", "FIFA", "OL", "OM", "DAZN", "SBT", "RTS", "RSI", "SRF", "VTM", "VRT", "NPO", "TVA", "RDS", "LCN", "ICI",
        "RDI", "ARTV", "MCM", "LFM", "RFM", "TVO", "APTN", "TFO", "CPAC", "EWTN", "AHC", "QUB", "BX1", "LN24", "MNM", "XITE", "VOO",
        "BBLACK", "IOTV", "KMT", "TMA", "MGGTV", "ESPN", "NCAA", "VIP", "USA", "UK", "F1", "MX", "FR", "ID", "TV2", "TV4", "SVT", "ATP",
        "WTA", "TTV", "DR", "NRK", "ORF", "ZDF", "ARD", "RAI", "MLB", "MLS", "WWE", "AEW", "PGA", "UHD", "BE1", "E!", "BIS", "CNA"}


def smart_case(s):
    if s != s.upper() or not re.search(r"[A-Z]{3}", s):
        return brand_case(s)
    out = []
    for i, w in enumerate(s.split()):
        bare = re.sub(r"[^A-Z0-9!]", "", w)
        if bare in ACRO or re.fullmatch(r"[A-Z]?\d+[A-Z]?\+?", w) or re.search(r"\d", w) and len(w) <= 4:
            out.append(w)
        elif i and w.lower() in SMALL:
            out.append(w.lower())
        else:
            out.append("-".join(p[:1] + p[1:].lower() for p in w.split("-")))
    t = " ".join(out)
    t = re.sub(r"\bL'(\w)", lambda m: "L'" + m.group(1).upper(), t)
    for k, v in DISPLAY_FIX.items():
        t = re.sub(r"\b" + k + r"\b", v, t)
    return brand_case(t)


def brand_case(t):
    """Graphie officielle de quelques marques, quelle que soit la casse d'origine."""
    t = re.sub(r"^bein[ -]sports?\b", "beIN SPORTS", t, flags=re.I)
    t = re.sub(r"\b(MAX|EXTRA) ?(\d+)\b", lambda m: m.group(1).upper() + " " + m.group(2), t, flags=re.I)
    return t


MONTHS = {m: i for i, m in enumerate(["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"], 1)}


def to_local_minutes(d, hh, mm, tz):
    """Minutes depuis minuit (heure de Paris) du jour de la maquette ; None si autre jour hors de la soirée."""
    base = dt.datetime(d.year, d.month, d.day, hh, mm) - dt.timedelta(minutes=tz) + dt.timedelta(minutes=LOCAL_UTC)
    return int((base - dt.datetime(TODAY.year, TODAY.month, TODAY.day)).total_seconds() // 60)


def parse_match(info, tz_default):
    """Lit « A vs B », la compétition et l'heure dans l'information entre crochets."""
    t = info.strip()
    start = None
    m = re.search(r"\((\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})(?::\d{2})?\)", t)
    if m:
        y, mo, d, hh, mm = map(int, m.groups())
        start = to_local_minutes(dt.date(y, mo, d), hh, mm, SERVER_UTC)
        t = t[:m.start()] + t[m.end():]
    else:
        m = re.search(r"(?:@\s*)?\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\w*\s+(\d{1,2})(?:st|nd|rd|th)?\s+(\d{1,2}):(\d{2})\s*([AP]M)\b", t, re.I)
        if m:
            mo, d, hh, mm, ap = MONTHS[m.group(1)[:3].lower()], int(m.group(2)), int(m.group(3)), int(m.group(4)), m.group(5).upper()
            hh = hh % 12 + (12 if ap == "PM" else 0)
            start = to_local_minutes(dt.date(TODAY.year, mo, d), hh, mm, US_UTC)
            t = t[:m.start()] + t[m.end():]
        else:
            m = re.search(r"\b(\d{1,2}):(\d{2})\s*(am|pm)?\b", t, re.I) or re.search(r"\b(\d{1,2})()\s*(am|pm)\b", t, re.I)
            if m:
                hh, mm = int(m.group(1)), int(m.group(2) or 0)
                if m.group(3) and m.group(3).lower() == "pm" and hh < 12:
                    hh += 12
                start = to_local_minutes(TODAY, hh, mm, SERVER_UTC)
                t = t[:m.start()] + t[m.end():]
    t = re.sub(r"\b(UPCOMING|LIVE NOW)\b|\bET\b|\(\s*\)|[=_]|^\s*((UHD|FHD|HD|SD|HEVC|4K)\s+)+", " ", t)
    t = re.sub(r"^\s*(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\w*\.?\s+\d{1,2}(st|nd|rd|th)?\s*[-–:|]\s*", "", t, flags=re.I)
    parts = [p.strip(" -:|") for p in re.split(r"\s+\|\s+", t) if p.strip(" -:|")]
    vs = re.compile(r"\s+(?:vs\.?|v|x|@)\s+", re.I)
    match_i = next((i for i, p in enumerate(parts) if vs.search(p)), None)
    comp = ""
    if match_i is None:
        title = parts[0] if parts else ""
        comp = " · ".join(parts[1:2])
    else:
        p = parts[match_i]
        cm = re.match(r"^(.{3,60}?)\s(?:-|:)\s(.+)$", p)
        if cm and vs.search(cm.group(2)):
            comp, p = cm.group(1), cm.group(2)
        p = re.sub(r"\s*\([^)]*\)\s*$", "", p)
        a, b = vs.split(p, maxsplit=1)
        title = f"{a.strip()} – {b.strip()}"
        others = [x for i, x in enumerate(parts) if i != match_i and not re.match(r"^(Quartas|Round|Ronde)\b", x)]
        comp = comp or (others[0] if others else "")
    title = re.sub(r"\s{2,}", " ", title).strip()
    if not title:
        return None
    sport = (comp + " " + title).lower()
    dur = 180 if re.search(r"cricket|tennis|golf|f1|grand prix|motogp", sport) else 150 if re.search(r"nba|nhl|nfl|basket|hockey|ncaa", sport) else 120
    return {"title": title, "sub": comp, "s": start, "e": start + dur if start is not None else None}


def parse_name(raw):
    s = raw.replace("‎", "").strip()
    prefix = ""
    for _ in range(2):                                     # « CA| (FR) Amitv », « INT| Latin-Arg| ESPN »
        pm = PREFIX_RX.match(s) or PREFIX2_RX.match(s)
        if not pm:
            break
        prefix = prefix or next(g for g in pm.groups() if g).upper()
        s = s[pm.end():]
    od = re.match(r"^OD\s+([^|]+)\|\s*(.+)$", s)          # « OD DISNEY+ | THE CHI » : boucle d'une série
    if od:
        s = od.group(2)
    info = ""
    bm = BRACKET_RX.search(s)
    if bm:
        info = bm.group(1)
        s = s[:bm.start()] + s[bm.end():]
    tags = [t.upper() for pair in TAG_RX.findall(s) for t in pair if t]
    s = TAG_RX.sub(" ", s)
    backup = any(t.startswith("BK") or t.replace("-", "") == "BACKUP" for t in tags)
    event_only = any("ONLY" in t for t in tags)
    quality = ""
    for rx, q in QUAL_RX:
        if re.search(rx, s, re.I):
            quality = quality or q
            s = re.sub(rx, " ", s, flags=re.I)
    s = NOISE_RX.sub(" ", s)
    s = re.sub(r"\s*\(\s*\)\s*|\s+-\s*$|^\s*-\s+", " ", s)
    s = re.sub(r"\s{2,}", " ", s).strip(" -|:")
    s = re.sub(r"^\((\w+)\)\s*-\s*", r"\1 ", s)              # « (SKWEEK) - EVENT 1 »
    return {"base": s, "prefix": prefix, "quality": quality or "Standard", "backup": backup, "event_only": event_only,
            "info": info, "od": bool(od)}


# ---------------------------------------------------------------- rangement
stats = collections.Counter()
found, order = {}, []
for st in streams:
    ci = catinfo[st["category_id"]]
    stats["entries"] += 1
    name = st["name"]
    if ci.get("junk") or re.match(r"^\s*Acc?ou?nt Information", name, re.I):
        stats["junk"] += 1
        continue
    if SEP_RX.search(name):
        stats["separators"] += 1
        continue
    p = parse_name(name)
    if not p["base"]:
        stats["junk"] += 1
        continue
    code = ci["code"]
    genre_cat = ci["genre"]
    if p["prefix"] in ("XXX",) or genre_cat == "adult":
        genre_cat = "adult"
    carib = p["prefix"] == "FR-CAR"
    base = p["base"]
    ev_slot = bool(p["info"]) or p["event_only"] or bool(re.search(r"\b(EVENTS?|PPV|LIVE ONLY|DIRECT|COURT|FIXTURES)\b\s*\d*|\bLIVE\s+\d+$", base, re.I)) \
        or (ci.get("eventish") and re.search(r"\s\d{2,3}$", base) is not None)
    if genre_cat == "h24" or p["od"]:
        kind = "h24"
    elif genre_cat == "adult":
        kind = "adult"
    elif ev_slot and genre_cat in ("sport", "event", ""):
        kind = "event"
    else:
        kind = ""
    key = (code, norm(base) + ("|car" if carib else ""))
    if key not in found:
        found[key] = {"key": key, "country": code, "base": base, "carib": carib, "versions": [], "groups": [], "raw": [],
                      "epg": [], "cat_genre": genre_cat, "cat_sub": ci["sub"], "kind": kind, "event": None, "infos": [],
                      "num": st["num"], "streams": []}
        order.append(key)
    c = found[key]
    c["versions"].append((p["quality"], p["backup"]))
    if ci["name"] not in c["groups"]:
        c["groups"].append(ci["name"])
    c["raw"].append((ci["name"], name))
    if st["epg_channel_id"]:
        c["epg"].append(st["epg_channel_id"].lower())
    if p["info"]:
        c["infos"].append(p["info"])
    if kind == "event":
        c["kind"] = "event"

# Fautes de frappe : deux noms presque identiques, même pays, même identifiant de guide -> une seule chaîne
merged_typos = []
by_epg = collections.defaultdict(list)
for k in order:
    c = found[k]
    for e in set(c["epg"]):
        by_epg[(c["country"], e)].append(k)
for (cc, e), ks in by_epg.items():
    ks = [k for k in dict.fromkeys(ks) if k in found]
    for i, a in enumerate(ks):
        for b in ks[i + 1:]:
            if a not in found or b not in found:
                continue
            na, nb = a[1], b[1]
            if "plus1" in na or "plus1" in nb or found[a]["carib"] != found[b]["carib"]:
                continue
            digits = lambda x: [int(d) for d in re.findall(r"\d+", x)]
            if digits(na) != digits(nb) or difflib.SequenceMatcher(None, na, nb).ratio() < 0.9:
                continue
            if True:
                A, B = found[a], found.pop(b)
                for f in ("versions", "raw", "epg", "infos"):
                    A[f] += B[f]
                A["groups"] += [g for g in B["groups"] if g not in A["groups"]]
                merged_typos.append((A["base"], B["base"]))
order = [k for k in order if k in found]


def house_ref(c):
    if c["carib"]:
        return None
    cc = c["country"]
    n = norm(c["base"])
    ref = house.get((cc, n))
    if not ref and cc in ALIASES and n in ALIASES[cc]:
        ref = house.get((cc, norm(ALIASES[cc][n])))
    return ref


def iptv_ref(c):
    for e in c["epg"]:
        if e in io_id:
            x = io_id[e]
            if norm(x["name"])[:4] == norm(c["base"])[:4]:
                return x
    cand = io_name.get(norm(c["base"]), [])
    want = IO_CC.get(c["country"])
    same = [x for x in cand if x.get("country") == want]
    return (same or [None])[0]


EVENT_BRANDS = [(r"^bein sports max", "beIN SPORTS MAX"), (r"^canal\+ live", "Canal+ Live"), (r"^rmc sport live", "RMC Sport Live"),
                (r"^ligue 1\+", "Ligue 1+"), (r"^l'equipe live", "L'Équipe Live"), (r"^dazn", "DAZN"), (r"^max\b", "MAX"),
                (r"^prime\b", "Prime Video"), (r"^disney", "Disney+"), (r"^roland garros", "Roland-Garros"),
                (r"^tennis", "Tennis TV"), (r"^skweek", "Skweek"), (r"^magnus", "Magnus"), (r"^fff", "FFF TV"),
                (r"^blue sport", "Blue Sport"), (r"^sky sport", "Sky Sport"), (r"^uefa", "UEFA"), (r"^ufc", "UFC")]
SPORT_BRANDS = [(r"^bein sports", "beIN SPORTS"), (r"^canal\+ (sport|foot|premier|league|360|motogp|docs)", "Canal+ Sport"),
                (r"^rmc (sport|talk)", "RMC Sport"), (r"^eurosport", "Eurosport"), (r"^ligue 1\+", "Ligue 1+"),
                (r"^dazn", "DAZN"), (r"^(rds|tva sports)", "RDS et TVA Sports"), (r"^mysports", "MySports"),
                (r"^blue sport", "Blue Sport"), (r"^(play sports|voo sport)", "Play et VOO Sport")]
RELIGION_RX = r"\b(aparecida|rede vida|gospel|novo tempo|pai eterno|terceiro anjo|cancao nova|mao amiga|kto|god|church|quran|coran|islam|evangeli\w*)\b"
OTHER_BRANDS = [("cine", r"^cine\+", "Ciné+"), ("cine", r"^ocs", "OCS"), ("cine", r"^canal\+ (cinema|grand ecran|box office)", "Canal+ Cinéma"),
                ("cine", r"^super ecran", "Super Écran"), ("cine", r"^canal play", "Canal Play"), ("cine", r"^a la carte", "À la carte"),
                ("docs", r"^planete\+", "Planète+"), ("docs", r"^(discovery|investigation discovery)", "Discovery"),
                ("docs", r"^(national geo|nat geo)", "National Geographic"),
                ("kids", r"^disney", "Disney"), ("kids", r"^nick", "Nickelodeon"), ("kids", r"^(cartoon|boomerang|cartoonito)", "Cartoon Network"),
                ("reg", r"^(france 3|f3)\b", "France 3 régions"), ("reg", r"^bfm (?!business|tv)", "BFM régions"),
                ("reg", r"(la )?1ere$|1ère$", "Outre-mer"), ("music", r"^trace", "Trace"), ("music", r"^mezzo", "Mezzo"),
                ("gen", r"^(ici tele|ici radio)", "ICI Radio-Canada"), ("gen", r"^tva\b", "TVA"), ("gen", r"^noovo", "Noovo"),
                ("gen", r"^record\b", "Record"), ("gen", r"^sbt\b", "SBT"), ("gen", r"^band\b", "Band"), ("gen", r"^globo", "Globo"),
                ("sport", r"^premiere\b", "Premiere"), ("sport", r"^conmebol", "Conmebol TV"), ("ent", r"^fazenda", "A Fazenda"),
                ("other", RELIGION_RX, "Religieuses")]


# Marques et mots courants dans les noms de chaînes, tous pays : sert quand la catégorie ne donne pas le genre
NAME_KW = [
    ("kids", r"\b(cartoon|toon|nick|nickelodeon|disney (jr|junior|xd|channel)|baby ?tv|boomerang|gloob|zoomoo|ra tim bum|gulli|tiji|piwi|boing|discovery kids|nat geo kids|kids?)\b|cartoonito"),
    ("docs", r"\b(discovery|nat ?geo|national geographic|history|h2|animal planet|smithsonian|curiosity|science|ushuaia|planete)\b"),
    ("sport", r"\b(sports?|espn|premiere|combate|conmebol|dazn|eurosport|bein|sportv|ufc|nba|nfl|golf|tennis|football|futebol|futbol)\b"),
    ("info", r"\b(news|noticias|cnn|globonews|bandnews|euronews|al jazeera|france 24|bbc world|info)\b"),
    ("music", r"\b(music|musica|mtv|bis|multishow|trace|mezzo|vh1|hits)\b"),
    ("cine", r"\b(hbo\+?|cine|cinema|film|films|movies?|megapix|tcm|amc|space|studio universal|paramount|telecine|star channel)\b"),
    ("series", r"\b(tnt series|tnt|warner|universal|sony|axn|syfy|fx|a&e|lifetime|series)\b"),
    ("ent", r"\b(comedy|e!|food|hgtv|tlc|h&h|fazenda|reality)\b|^e!$"),
    ("gen", r"^(globo|record|sbt|band|rede ?tv|tv brasil|tv cultura|tv gazeta|anhanguera|tv tem|tv tribuna|tv vanguarda|tv verdes mares|tv diario|tv galega)\b"),
]
RELIGION_RX_UNUSED = r"\b(aparecida|rede vida|gospel|novo tempo|pai eterno|terceiro anjo|cancao nova|mao amiga|kto|god|church|quran|coran|islam|evangeli\w*)\b"


def name_genre(name):
    s = simple(name)
    for g, rx in NAME_KW:
        if re.search(rx, s):
            return g
    return None


def event_brand(name):
    s = simple(name)
    for rx, b in EVENT_BRANDS:
        if re.search(rx, s):
            return b
    stem = re.sub(r"\s*\d+$", "", name).strip()
    return smart_case(stem) if stem else ""


out = []
src_count = collections.Counter()
for k in order:
    c = found[k]
    ref = house_ref(c)
    io = None if ref else iptv_ref(c)
    if ref:
        display = ref["name"]
    elif io and not c["kind"]:
        display = io["name"]
    else:
        display = smart_case(c["base"])
    if c["carib"]:
        display += " (Antilles)"
    # genre : dictionnaire maison, puis catégorie du fournisseur, puis iptv-org
    if c["kind"] in ("event", "h24", "adult"):
        genre, source = c["kind"], "catégorie"
    elif ref:
        genre, source = ref["genre"], "dictionnaire"
    elif c["cat_genre"] and c["cat_genre"] != "event":
        genre, source = c["cat_genre"], "catégorie"
    elif name_genre(display):
        genre, source = name_genre(display), "nom"
    elif io and io.get("categories"):
        genre, source = IO_GENRE.get(io["categories"][0], "other"), "iptv-org"
    elif c["cat_genre"] == "event":
        genre, source = "sport", "catégorie"
    else:
        genre, source = "other", "aucune"
    if c["carib"]:
        genre = "reg"
    src_count[source] += 1
    sub = ""
    s = simple(display)
    if genre == "event":
        sub = c["cat_sub"] if c["country"] == "INT" and c["cat_sub"] else event_brand(display)
    elif genre == "sport":
        sub = next((b for rx, b in SPORT_BRANDS if re.search(rx, s)), "")
    elif genre == "h24":
        g = " ".join(c["groups"]).upper()
        sub = "Séries" if c["kind"] == "h24" and any("ON DEMAND" in x.upper() for x in c["groups"]) else \
            next((b for rx, b in ((r"box ?office", "Canal+ Box Office"), (r"netflix", "Netflix Première"), (r"^play", "Play")) if re.search(rx, s)), "")
    elif genre == "reg":
        sub = "Outre-mer" if c["carib"] else next((b for g2, rx, b in OTHER_BRANDS if g2 == "reg" and re.search(rx, s)), "Locales")
    else:
        sub = next((b for g2, rx, b in OTHER_BRANDS if g2 == genre and re.search(rx, s)), "")
    if c["country"] == "INT" and genre in ("sport", "other") and c["cat_sub"]:
        sub = c["cat_sub"]
    # versions et secours
    qs = []
    for q, b in c["versions"]:
        if q not in qs:
            qs.append(q)
    if len(qs) > 1 and "Standard" in qs:
        qs.remove("Standard")
    if any(b for _, b in c["versions"]):
        qs.append("Secours")
    qs = sorted(qs, key=ORDER.index)
    ev = None
    for info in c["infos"]:
        tz = US_UTC if c["country"] in ("US", "CA") else SERVER_UTC
        ev = parse_match(info, tz)
        if ev:
            break
    if ev and genre != "event":
        genre = "event"
        sub = c["cat_sub"] if c["country"] == "INT" and c["cat_sub"] else event_brand(display)
    tnt = ref["tnt"] if ref and "plus1" not in k[1] else 0
    out.append({"name": display, "country": c["country"], "genre": genre, "sub": sub, "versions": qs, "groups": c["groups"],
                "tnt": tnt, "logo": ref["logo"] if ref else "", "rich": bool(ref and ref["name"] in rich_names and c["country"] == "FR"),
                "epg": bool(c["epg"]), "rank": (tnt or 999, c["num"]), "event": ev, "source": source, "raw": c["raw"],
                "carib": c["carib"]})

# Une seule fiche par nom affiché dans un même pays (ex. deux écritures de la même chaîne non rapprochées)
seen = {}
uniq = []
for c in out:
    kk = (c["country"], c["name"])
    if kk in seen:
        a = seen[kk]
        a["versions"] = sorted(set(a["versions"]) | set(c["versions"]), key=ORDER.index)
        if len(a["versions"]) > 1 and "Standard" in a["versions"]:
            a["versions"].remove("Standard")
        a["raw"] += c["raw"]
        a["groups"] += [g for g in c["groups"] if g not in a["groups"]]
        a["epg"] = a["epg"] or c["epg"]
        a["event"] = a["event"] or c["event"]
        a["tnt"] = a["tnt"] or c["tnt"]
        continue
    seen[kk] = c
    uniq.append(c)
out = uniq

# Sous-groupes trop petits -> « Autres » (sauf événements d'une région internationale)
cnt = collections.Counter((c["country"], c["genre"], c["sub"]) for c in out if c["sub"])
for c in out:
    if c["sub"] and cnt[(c["country"], c["genre"], c["sub"])] < 2 and c["genre"] != "reg":
        c["sub"] = ""

# ---------------------------------------------------------------- statistiques (liste entière)
visible = [c for c in out if c["genre"] != "adult"]
now_min = 21 * 60 + 47
tonight = [c for c in visible if c["event"] and c["event"]["s"] is not None and c["event"]["e"] > 20 * 60 and c["event"]["s"] < 30 * 60]
today_ev = [c for c in visible if c["event"] and c["event"]["s"] is not None and 0 <= c["event"]["s"] < 30 * 60]
codes = sorted({c["country"] for c in visible})
st_out = {
    "rawEntries": stats["entries"], "rawGroups": sum(1 for c in cats if any(s["category_id"] == c["category_id"] for s in streams[:1]) or True),
    "countries": len(codes), "channels": len(visible), "separators": stats["separators"], "junk": stats["junk"],
    "classifiedPct": round(100 * sum(1 for c in visible if c["genre"] != "other") / len(visible)),
    "eventChannels": sum(1 for c in visible if c["genre"] == "event"),
    "eventsAnnounced": sum(1 for c in visible if c["event"]),
    "eventsToday": len(today_ev), "eventsTonight": len(tonight),
    "adult": sum(1 for c in out if c["genre"] == "adult"),
    "adultEntries": sum(len(c["raw"]) for c in out if c["genre"] == "adult"),
    "epgPct": round(100 * sum(1 for c in visible if c["epg"]) / len(visible)),
}
st_out["rawGroups"] = len({s["category_id"] for s in streams})
st_out["merged"] = st_out["rawEntries"] - st_out["separators"] - st_out["junk"] - len(out)
# Chaînes numérotées du dictionnaire (la TNT en France) absentes de la liste, dans les pays qu'elle a
numbered = {(c["country"], c["tnt"]) for c in out if c["tnt"]}
listed = {c["country"] for c in out}
st_out["numberedFound"] = len(numbered)
st_out["numberedMissing"] = [d["name"] for d in house.values()
                             if d["tnt"] and d["country"] in listed and (d["country"], d["tnt"]) not in numbered]
log.append("STATISTIQUES " + json.dumps(st_out, ensure_ascii=False))
log.append("Sources du genre : " + json.dumps(src_count, ensure_ascii=False))
log.append(f"Fautes de frappe rapprochées : {len(merged_typos)} " + json.dumps(merged_typos[:30], ensure_ascii=False))

# ---------------------------------------------------------------- pays détaillés pour les maquettes
by_cc = collections.defaultdict(list)
for c in visible:
    by_cc[c["country"]].append(c)
for cc in DETAILED:
    L = by_cc[cc]
    g = collections.Counter(c["genre"] for c in L)
    log.append(f"\n== {cc} {COUNTRY[cc][0]} : {len(L)} chaînes · {sum(len(c['raw']) for c in L)} entrées · genres {dict(g)}")
    others = [c["name"] for c in L if c["genre"] == "other"]
    log.append(f"   « Autres » ({len(others)}) : {others[:40]}")
    subs = collections.Counter((c["genre"], c["sub"]) for c in L if c["sub"])
    log.append("   Sous-groupes : " + "; ".join(f"{GENRE_NAME[a]} › {b} {n}" for (a, b), n in sorted(subs.items())))
    evs = [c for c in L if c["event"]]
    log.append(f"   Matchs lus : {len(evs)} · ex. " + " | ".join(f"{c['name']} = {c['event']['sub']} · {c['event']['title']} @ {c['event']['s']}" for c in evs[:6]))
fr_missing = [d["name"] for d in house.values() if d["country"] == "FR" and not any(c["country"] == "FR" and c["name"] == d["name"] for c in out)]
log.append(f"\nDictionnaire FR non retrouvé ({len(fr_missing)}) : {fr_missing}")

rank_cc = {cc: i for i, cc in enumerate(DETAILED)}
det = sorted((c for c in visible if c["country"] in DETAILED), key=lambda c: (rank_cc[c["country"]], c["rank"]))
for i, c in enumerate(det):
    c["rank"] = i
all_cc = collections.Counter(c["country"] for c in visible)
all_entries = collections.Counter()
for c in visible:
    all_entries[c["country"]] += len(c["raw"])
countries = [{"code": cc, "name": COUNTRY[cc][0], "cont": CONT[COUNTRY[cc][1]], "channels": all_cc[cc], "entries": all_entries[cc],
              "detailed": True} for cc in DETAILED]
countries += [{"code": cc, "name": COUNTRY[cc][0], "cont": CONT[COUNTRY[cc][1]], "channels": n, "entries": all_entries[cc], "detailed": False}
              for cc, n in all_cc.most_common() if cc not in DETAILED]
groups = []
for cat in cats:
    ci = catinfo[cat["category_id"]]
    if ci.get("junk") or ci.get("code") not in DETAILED or ci.get("genre") == "adult":
        continue
    n = sum(1 for s in streams if s["category_id"] == cat["category_id"])
    if n:
        groups.append({"name": cat["category_name"].strip(), "n": n, "country": ci["code"]})

# ---------------------------------------------------------------- exemples pour l'écran « Premier rangement »
def find(name, cc="FR"):
    return next(c for c in out if c["name"] == name and c["country"] == cc)


def ex_rows(c, limit=7):
    rows = [{"group": g, "raw": r} for g, r in c["raw"]]
    return rows[:limit]


tf1, tf1p = find("TF1"), find("TF1 +1")
cfoot = max((c for c in visible if c["country"] == "FR" and len(c["raw"]) >= 6 and any("[BK" in r for _, r in c["raw"])), key=lambda c: len(c["raw"]))
uefa = next(c for c in visible if c["country"] == "INT" and c["event"] and "vs" in " ".join(r for _, r in c["raw"]) and re.search(r"\d{1,2}:\d{2}pm", " ".join(r for _, r in c["raw"])))
dazn = next(c for c in visible if c["country"] == "FR" and c["event"] and re.search(r"\(\d{4}-", " ".join(r for _, r in c["raw"])) and c["event"]["e"] and c["event"]["e"] > now_min)
waiting = next(c for c in visible if c["country"] == "FR" and c["genre"] == "event" and not c["event"] and any("EVENT ONLY" in r.upper() for _, r in c["raw"]))
typo = next((c for c in visible if c["country"] == "FR" and any(a == c["name"] or smart_case(a) == c["name"] for a, _ in merged_typos)), None)
if typo is None:
    typo = next(c for c in visible if c["country"] == "FR" and len({norm(parse_name(r)["base"]) for _, r in c["raw"]}) > 1)
seps = [(catinfo[s["category_id"]]["name"], s["name"]) for s in streams if SEP_RX.search(s["name"]) and catinfo[s["category_id"]].get("code") == "FR"][:3]
junk = next(((catinfo[s["category_id"]]["name"], s["name"]) for s in streams if re.match(r"^\s*Acc?ou?nt Information", s["name"], re.I)), None)


def clean_card(c):
    return {"name": c["name"], "genre": GENRE_NAME[c["genre"]], "sub": c["sub"], "versions": c["versions"], "tnt": c["tnt"],
            "event": c["event"], "country": COUNTRY[c["country"]][0]}


examples = [
    {"title": "Une chaîne, six entrées", "raw": ex_rows(tf1, 5) + ex_rows(tf1p, 1), "clean": [clean_card(tf1), clean_card(tf1p)]},
    {"title": "Les secours reconnus", "raw": ex_rows(cfoot, 7), "clean": [clean_card(cfoot)]},
    {"title": "Le match lu dans le nom", "raw": ex_rows(uefa, 1) + ex_rows(dazn, 1) + ex_rows(waiting, 1),
     "clean": [clean_card(uefa), clean_card(dazn), clean_card(waiting)]},
    {"title": "Les décorations retirées", "raw": [{"group": g, "raw": r, "drop": True} for g, r in seps] +
     ([{"group": junk[0], "raw": junk[1], "drop": True}] if junk else []) + ex_rows(typo, 3), "clean": [clean_card(typo)]},
]
for e in examples:
    log.append("\n" + e["title"])
    for r in e["raw"]:
        log.append(f"    {r['group'][:28]:28s} | {r['raw']}")
    for c in e["clean"]:
        log.append(f"    → {c}")

result = {
    "stats": st_out,
    "genres": [{"id": g, "name": n} for g, n in GENRES],
    "countries": countries,
    "channels": [{k: c[k] for k in ("name", "country", "genre", "sub", "versions", "groups", "tnt", "logo", "rich", "epg", "rank", "event", "source")}
                 for c in det],
    "groups": groups,
    "examples": examples,
}
json.dump(result, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(REPORT, "w", encoding="utf-8").write("\n".join(log))
print("\n".join(log[:3]))
print(f"{OUT} : {len(det)} chaînes détaillées ({', '.join(f'{cc} {len(by_cc[cc])}' for cc in DETAILED)}), {len(countries)} pays et régions, {len(groups)} listes brutes")
