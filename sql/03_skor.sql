CREATE OR REPLACE FUNCTION mesafe_puani(d double precision)
RETURNS numeric LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE
           WHEN d IS NULL  THEN 0
           WHEN d <= 300   THEN 100
           WHEN d >= 1500  THEN 0
           ELSE round((100 * (1500 - d) / 1200)::numeric, 1)
         END;
$$;
DROP TABLE IF EXISTS izgara_skor CASCADE;

CREATE TABLE izgara_skor AS
WITH mesafeler AS (
  SELECT z.id, z.geom,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='durak')  AS d_durak,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='market') AS d_market,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='eczane') AS d_eczane,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='spor')   AS d_spor,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='kafe')   AS d_kafe,
    (SELECT min(ST_Distance(ST_Centroid(z.geom)::geography, o.geom::geography)) FROM olanaklar o WHERE o.tur='park')   AS d_park
  FROM izgara z
)
SELECT id, geom,
       round(d_durak::numeric)  AS d_durak,
       round(d_market::numeric) AS d_market,
       round(d_eczane::numeric) AS d_eczane,
       round(d_spor::numeric)   AS d_spor,
       round(d_kafe::numeric)   AS d_kafe,
       round(d_park::numeric)   AS d_park,
       round(  0.30*mesafe_puani(d_durak)  + 0.25*mesafe_puani(d_market)
             + 0.15*mesafe_puani(d_eczane) + 0.15*mesafe_puani(d_spor)
             + 0.10*mesafe_puani(d_kafe)   + 0.05*mesafe_puani(d_park), 1) AS skor
FROM mesafeler;

ALTER TABLE izgara_skor ADD PRIMARY KEY (id);
CREATE INDEX izgara_skor_geom_idx ON izgara_skor USING GIST (geom);