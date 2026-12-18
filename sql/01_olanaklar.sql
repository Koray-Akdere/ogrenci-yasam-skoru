DROP TABLE IF EXISTS olanaklar CASCADE;

CREATE TABLE olanaklar (
  id      serial PRIMARY KEY,
  tur     varchar(20) NOT NULL
          CHECK (tur IN ('durak','market','eczane','spor','kafe','park')),
  ad      varchar(150),
  kaynak  varchar(10) NOT NULL DEFAULT 'osm'
          CHECK (kaynak IN ('osm','elle')),
  geom    geometry(Point, 4326) NOT NULL
);
    CREATE INDEX olanaklar_geom_idx ON olanaklar USING GIST (geom);
    -- Duraklar: name sütunu yok → ad NULL
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'durak', NULL, geom
    FROM osm_durak_n;

    -- Marketler (alan): name var, poligonu noktaya çeviriyoruz
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'market', name, ST_PointOnSurface(geom)
    FROM osm_market_a;

    -- Marketler (nokta): name var, geom zaten nokta
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'market', name, geom
    FROM osm_market_n;

    -- Bakkallar (nokta): 'market' türüne giriyor
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'market', name, geom
    FROM osm_bakkal_n;

    -- Bakkallar (alan): poligon → nokta
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'market', name, ST_PointOnSurface(geom)
    FROM osm_bakkal_a;

    -- Eczaneler (nokta)
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'eczane', name, geom
    FROM osm_eczane_n;

    -- Spor salonları (nokta)
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'spor', name, geom
    FROM osm_spor_n;

    -- Spor salonları (alan): name sütunu yok → NULL, poligon → nokta
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'spor', NULL, ST_PointOnSurface(geom)
    FROM osm_spor_a;

    -- Kafeler (nokta)
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'kafe', name, geom
    FROM osm_kafe_n;

    -- Kafeler (alan): poligon → nokta
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'kafe', name, ST_PointOnSurface(geom)
    FROM osm_kafe_a;

    -- Parklar (alan): poligon → nokta
    INSERT INTO olanaklar (tur, ad, geom)
    SELECT 'park', name, ST_PointOnSurface(geom)
    FROM osm_park_a;