-- 02_izgara.sql  Analiz ızgarası (250 m)
-- Çalışma alanı iki parçadan oluşur:
--   1) mahalle sınırları (osm_mahalle_a): Serdivan ve Adapazarı merkezi mahalleleri,
--   2) olanak noktalarının 500 m çevresi (yerleşik alanın mahalle tablosuna girmeyen kısımları).
-- Kenar etkisi olmasın diye ikinci parça, olanak verisinin çekildiği kutunun
-- (S 40.70, W 30.24, N 40.80, E 30.44) her kenarından 1.5 km içeride kesilir.

DROP TABLE IF EXISTS izgara CASCADE;

CREATE TABLE izgara AS
WITH kutu AS (
  -- veri kutusunun 1.5 km içeri çekilmiş hali (enlemde ~0.0135°, boylamda ~0.0178°)
  SELECT ST_Transform(ST_MakeEnvelope(30.258, 40.7135, 30.422, 40.7865, 4326), 32636) AS g
),
mah AS (
  SELECT ST_Transform(ST_Union(geom), 32636) AS g FROM osm_mahalle_a
),
ek AS (
  -- tüm olanakların 500 m tamponunu birleştir, kutuyla kes
  SELECT ST_Intersection(ST_Union(ST_Buffer(ST_Transform(o.geom, 32636), 500)),
                         (SELECT g FROM kutu)) AS g
  FROM olanaklar o
),
alan AS (
  SELECT ST_Union(mah.g, ek.g) AS g FROM mah, ek
)
SELECT row_number() OVER ()::int AS id,
       ST_Transform(h.geom, 4326)::geometry(Polygon, 4326) AS geom
FROM alan, ST_SquareGrid(250, alan.g) AS h      -- alanın kapsayan kutusunu 250 m karelere böl
WHERE ST_Intersects(h.geom, alan.g);            -- sadece alana değen kareleri tut

ALTER TABLE izgara ADD PRIMARY KEY (id);
CREATE INDEX izgara_geom_idx ON izgara USING GIST (geom);

SELECT count(*) AS hucre_sayisi FROM izgara;