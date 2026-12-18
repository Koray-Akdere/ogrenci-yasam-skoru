#!/usr/bin/env python3
"""
mahalle_sinirlari.py
Çalışma alanındaki mahalle sınırlarını OSM'den (Overpass API, boundary=administrative,
admin_level=8) çeker ve sql/08_mahalle_sinirlari.sql dosyasını üretir. Serdivan
mahalleleri QGIS'te QuickOSM ile alındı; bu betik Adapazarı merkezindeki mahalleleri tamamlar.

SQL dosyası yalnızca şu mahalleleri alır:
  - osm_mahalle_a tablosunda olmayanlar (aynı osm_id yok, QuickOSM mahalleleriyle örtüşmüyor),
  - alanının en az %60'ı yerleşik alanın içinde kalanlar
    (kırsal ve büyük mahalleler çalışma alanını veri kutusunun dışına taşımasın diye).

Çalıştırma (WSL, ~/ogrenci-skor içinde):  python3 veri/mahalle_sinirlari.py
"""
import json, time, urllib.parse, urllib.request

# Güney, Batı, Kuzey, Doğu: Serdivan + Adapazarı merkezi çevresi
S, W, N, E = 40.720, 30.300, 40.800, 30.430
BBOX = f"{S},{W},{N},{E}"

SORGU = f"""
[out:json][timeout:180];
relation["boundary"="administrative"]["admin_level"="8"]({BBOX});
out geom;
"""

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

def sql_metin(s):
    return "NULL" if not s else "'" + str(s).replace("'", "''")[:150] + "'"

sonuc = cek()
satirlar = []
for rel in sonuc.get("elements", []):
    if rel.get("type") != "relation":
        continue
    t = rel.get("tags", {})
    # Sınır ilişkisinin dış ve iç halkalarını oluşturan yolları çizgi olarak topla;
    # poligonu PostGIS ST_BuildArea ile kendisi kuracak.
    cizgiler = []
    for uye in rel.get("members", []):
        if uye.get("type") != "way" or uye.get("role") not in ("outer", "inner", ""):
            continue
        noktalar = uye.get("geometry") or []
        if len(noktalar) < 2:
            continue
        cizgiler.append("(" + ", ".join(f"{p['lon']} {p['lat']}" for p in noktalar) + ")")
    if not cizgiler:
        continue
    wkt = "MULTILINESTRING(" + ", ".join(cizgiler) + ")"
    satirlar.append(f"  ('{rel['id']}', {sql_metin(t.get('name'))}, {sql_metin(t.get('admin_level'))}, "
                    f"{sql_metin(t.get('wikidata'))}, ST_GeomFromText('{wkt}', 4326))")

print(f"Overpass'tan gelen mahalle sayısı: {len(satirlar)}")
if sonuc.get("remark"):
    print("Overpass notu:", sonuc["remark"])
if not satirlar:
    raise SystemExit("Hiç mahalle gelmedi, SQL dosyası yazılmadı. Birkaç dakika sonra tekrar deneyin.")
degerler = ",\n".join(satirlar)

sql = f"""-- 08_mahalle_sinirlari.sql  (veri/mahalle_sinirlari.py tarafından üretildi)
-- Adapazarı merkezindeki mahalle sınırları. Kapsam: {BBOX} (S,W,N,E)
-- 02_izgara.sql'den ÖNCE çalıştırılır.

CREATE TEMP TABLE mah_cizgi (osm_id text, ad text, admin_level text, wikidata text, cizgi geometry);
INSERT INTO mah_cizgi VALUES
{degerler};

-- Çizgilerden poligon kur (dış halkalar + iç boşluklar)
CREATE TEMP TABLE mah_yeni AS
SELECT osm_id, ad, admin_level, wikidata,
       ST_Multi(ST_CollectionExtract(ST_MakeValid(ST_BuildArea(cizgi)), 3))::geometry(MultiPolygon, 4326) AS geom
FROM mah_cizgi;

-- Yerleşik alan (uygunluk kontrolü için): QuickOSM mahalleleri + olanakların 500 m çevresi,
-- 02_izgara.sql'deki gibi 250 m karelere yuvarlanmış hâli
CREATE TEMP TABLE izgara_alan AS
WITH kutu AS (SELECT ST_Transform(ST_MakeEnvelope(30.258, 40.7135, 30.422, 40.7865, 4326), 32636) AS g),
mah AS (SELECT ST_Transform(ST_Union(geom), 32636) AS g FROM osm_mahalle_a),
ek AS (SELECT ST_Intersection(ST_Union(ST_Buffer(ST_Transform(o.geom, 32636), 500)), (SELECT g FROM kutu)) AS g
       FROM olanaklar o),
alan AS (SELECT ST_Union(mah.g, ek.g) AS g FROM mah, ek)
SELECT ST_Transform(ST_Union(h.geom), 4326) AS g
FROM alan, ST_SquareGrid(250, alan.g) AS h
WHERE ST_Intersects(h.geom, alan.g);

INSERT INTO osm_mahalle_a (geom, full_id, osm_id, osm_type, admin_level, wikidata, type, name, boundary)
SELECT y.geom, 'r' || y.osm_id, y.osm_id, 'relation', y.admin_level, y.wikidata,
       'boundary', y.ad, 'administrative'
FROM mah_yeni y, izgara_alan iz
WHERE y.geom IS NOT NULL AND NOT ST_IsEmpty(y.geom)
  -- zaten tabloda olanları ekleme
  AND NOT EXISTS (SELECT 1 FROM osm_mahalle_a m WHERE m.osm_id = y.osm_id)
  AND NOT EXISTS (SELECT 1 FROM osm_mahalle_a m
                  WHERE ST_Intersects(m.geom, y.geom)
                    AND ST_Area(ST_Intersection(m.geom, y.geom)) > 0.2 * ST_Area(y.geom))
  -- alanının en az %60'ı yerleşik alanın içinde olsun
  AND ST_Area(ST_Intersection(y.geom, iz.g)) >= 0.6 * ST_Area(y.geom)
RETURNING name;

SELECT count(*) AS toplam_mahalle FROM osm_mahalle_a;
"""
with open("sql/08_mahalle_sinirlari.sql", "w", encoding="utf-8") as f:
    f.write(sql)
print("Yazıldı: sql/08_mahalle_sinirlari.sql")