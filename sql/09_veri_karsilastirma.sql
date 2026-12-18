-- 09_veri_karsilastirma.sql  Veri kaynaklarının skora etkisi
-- Aynı ızgarada skoru üç veri senaryosuyla yeniden hesaplar ve özetler:
--   1) yalnızca OSM,  2) OSM + elle eklenenler,  3) OSM + elle + SAKUS (nihai veri)
-- Puan ve ağırlıklar 03_skor.sql ile aynıdır: <=300 m 100 puan, >=1500 m 0 puan, arası doğrusal.
-- Tabloları değiştirmez, yalnızca sonuç döndürür.

WITH senaryo(sira, ad, kaynaklar) AS (
  VALUES (1, 'Yalnızca OSM',        ARRAY['osm']),
         (2, 'OSM + elle',          ARRAY['osm', 'elle']),
         (3, 'OSM + elle + SAKUS',  ARRAY['osm', 'elle', 'sakus'])
),
hucre AS (
  SELECT id, ST_Centroid(geom) AS c FROM izgara
),
tur(tur, agirlik) AS (
  VALUES ('durak', 0.30), ('market', 0.25), ('eczane', 0.15),
         ('spor', 0.15), ('kafe', 0.10), ('park', 0.05)
),
mesafe AS (
  -- 1500 m içinde o türden nokta yoksa puan zaten 0 olur
  SELECT s.sira, s.ad, h.id, t.tur, t.agirlik,
         COALESCE((SELECT min(ST_Distance(h.c::geography, o.geom::geography))
                   FROM olanaklar o
                   WHERE o.tur = t.tur
                     AND o.kaynak = ANY (s.kaynaklar)
                     AND ST_DWithin(h.c::geography, o.geom::geography, 1500)), 99999) AS d
  FROM senaryo s, hucre h, tur t
),
skor AS (
  SELECT sira, ad, id,
         sum(agirlik * GREATEST(0, LEAST(100, 100 * (1500 - d) / 1200.0))) AS skor,
         max(d) FILTER (WHERE tur = 'durak') AS d_durak
  FROM mesafe
  GROUP BY sira, ad, id
)
SELECT ad AS senaryo,
       count(*)                                              AS hucre,
       round(avg(skor)::numeric, 1)                          AS ort_skor,
       count(*) FILTER (WHERE skor >= 75)                    AS skor75,
       count(*) FILTER (WHERE d_durak > 1000 AND skor > 50)  AS durak_1km,
       count(*) FILTER (WHERE d_durak > 500  AND skor > 50)  AS durak_500m
FROM skor
GROUP BY sira, ad
ORDER BY sira;
