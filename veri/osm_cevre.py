#!/usr/bin/env python3
"""
osm_cevre.py
Veri kutusundaki OSM olanaklarını Overpass API'den çeker ve sql/06_osm_cevre.sql
dosyasını üretir. Kampüs çevresindeki çekirdek kutu QGIS'te QuickOSM ile alındığı için
bu betik yalnızca o kutunun dışında kalan nesneleri ekler.

Kapsam: mahallelerin tamamı + her yönde ~1.5 km tampon (puanın sıfırlandığı mesafe),
böylece kenardaki hücreler alan dışındaki olanakları da "görür".

Çalıştırma (WSL, ~/ogrenci-skor içinde):  python3 veri/osm_cevre.py
"""
import json, time, urllib.parse, urllib.request

# Güney, Batı, Kuzey, Doğu (mahalle sınırları + ~1.5 km tampon)
S, W, N, E = 40.700, 30.240, 40.800, 30.440
BBOX = f"{S},{W},{N},{E}"

# QGIS'te QuickOSM ile alınan çekirdek kutu. Bu kutunun içindeki OSM nesneleri
# 01_olanaklar.sql ile tabloya girer; bu betik yalnızca dışındakileri ekler.
QUICKOSM_KUTU = (30.300369, 40.7314737, 30.4029155, 40.7691787)

SORGU = f"""
[out:json][timeout:180];
(
  node["highway"="bus_stop"]({BBOX});
  nwr["shop"="supermarket"]({BBOX});
  nwr["shop"="convenience"]({BBOX});
  nwr["amenity"="pharmacy"]({BBOX});
  nwr["leisure"="fitness_centre"]({BBOX});
  nwr["amenity"="cafe"]({BBOX});
  nwr["leisure"="park"]({BBOX});
);
out center tags;
"""

# Overpass sunucuları sık sık 502/504 veriyor: sırayla ve birkaç kez dene
SUNUCULAR = [
    "https://overpass-api.de/api/interpreter",
    "https://lz4.overpass-api.de/api/interpreter",
    "https://z.overpass-api.de/api/interpreter",
]

def cek():
    veri = urllib.parse.urlencode({"data": SORGU}).encode()
    for deneme in range(3):
        for url in SUNUCULAR:
            try:
                print(f"Deneniyor: {url} (tur {deneme + 1})")
                istek = urllib.request.Request(url, data=veri,
                                               headers={"User-Agent": "ogrenci-skor-cbs-odevi"})
                with urllib.request.urlopen(istek, timeout=200) as r:
                    return json.load(r)
            except Exception as hata:
                print("  olmadı:", hata)
                time.sleep(5)
    raise SystemExit("Overpass'a ulaşılamadı. Birkaç dakika sonra tekrar deneyin.")

def tur_bul(t):
    if t.get("highway") == "bus_stop":                       return "durak"
    if t.get("shop") in ("supermarket", "convenience"):     return "market"
    if t.get("amenity") == "pharmacy":                       return "eczane"
    if t.get("leisure") == "fitness_centre":                 return "spor"
    if t.get("amenity") == "cafe":                           return "kafe"
    if t.get("leisure") == "park":                           return "park"
    return None

def sql_metin(s):
    return "NULL" if not s else "'" + s.replace("'", "''")[:150] + "'"

sonuc = cek()
satirlar = []
for el in sonuc.get("elements", []):
    t = el.get("tags", {})
    tur = tur_bul(t)
    # nokta ise lat/lon, alan (way/relation) ise "center" koordinatı
    lat = el.get("lat") or el.get("center", {}).get("lat")
    lon = el.get("lon") or el.get("center", {}).get("lon")
    if tur and lat and lon:
        satirlar.append(f"  ('{tur}', {sql_metin(t.get('name'))}, {lon}, {lat})")

print(f"Overpass'tan gelen olanak sayısı: {len(satirlar)}")

x1, y1, x2, y2 = QUICKOSM_KUTU
degerler = ",\n".join(satirlar)
sql = f"""-- 06_osm_cevre.sql  (veri/osm_cevre.py tarafından üretildi)
-- Veri kutusundaki OSM olanakları. Kapsam: {BBOX} (S,W,N,E)
-- Eklenenler: QuickOSM çekirdek kutusunun DIŞINDA kalanlar ve 50 m içinde aynı türden nokta olmayanlar

CREATE TEMP TABLE osm_yeni (tur text, ad text, lon float8, lat float8);
INSERT INTO osm_yeni VALUES
{degerler};

INSERT INTO olanaklar (tur, ad, kaynak, geom)
SELECT y.tur, y.ad, 'osm', ST_SetSRID(ST_MakePoint(y.lon, y.lat), 4326)
FROM osm_yeni y
WHERE NOT ST_Within(ST_SetSRID(ST_MakePoint(y.lon, y.lat), 4326),
                    ST_MakeEnvelope({x1}, {y1}, {x2}, {y2}, 4326))
  AND NOT EXISTS (
    SELECT 1 FROM olanaklar o
    WHERE o.tur = y.tur
      AND ST_DWithin(o.geom::geography, ST_SetSRID(ST_MakePoint(y.lon, y.lat), 4326)::geography, 50)
  );

SELECT kaynak, tur, count(*) FROM olanaklar GROUP BY kaynak, tur ORDER BY kaynak, tur;
"""
with open("sql/06_osm_cevre.sql", "w", encoding="utf-8") as f:
    f.write(sql)
print("Yazıldı: sql/06_osm_cevre.sql")