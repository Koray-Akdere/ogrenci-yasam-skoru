DROP VIEW IF EXISTS mahalle_ozet;

CREATE VIEW mahalle_ozet AS
SELECT
  m.id,
  m.name                          AS ad,
  round(avg(s.skor), 1)           AS ort_skor,
  max(s.skor)                     AS max_skor,
  count(s.id)                     AS hucre_sayisi,
  (SELECT count(*) FROM olanaklar o
    WHERE ST_Within(o.geom, m.geom)) AS olanak_sayisi,
  m.geom
FROM osm_mahalle_a m
JOIN izgara_skor s
  ON ST_Within(ST_Centroid(s.geom), m.geom)
GROUP BY m.id;