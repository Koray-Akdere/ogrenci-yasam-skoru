-- 05_elle_eklenen.sql
-- OSM'de eksik olan olanakların elle eklenmesi (kaynak = 'elle')
-- Konumlar: Google Haritalar'da tek tek bakılarak alınan gerçek koordinatlar (13.12.2026)
-- Toplam 61 aday nokta: durak 28, spor 17, kafe 10, market 6
-- Izgara dışında ama 1.5 km içinde kalan noktalar da eklendi: kenardaki hücrelerin skoru doğru hesaplansın (kenar etkisi)

-- Dosya iki kez çalışırsa aynı noktalar tekrar eklenmesin diye önce eski elle eklenenleri sil
-- (QGIS'te elle eklediklerin ad sütununda '[G]' ile başlamadığı için silinmez)
DELETE FROM olanaklar WHERE kaynak = 'elle' AND ad LIKE '[G] %';

WITH yeni (tur, ad, lon, lat) AS (
  VALUES
  ('durak', 'Sakarya Üniversitesi Otobüs ve Dolmuş Durakları', 30.3289517, 40.7403243),
  ('durak', 'Minibüs Durağı (Kampüs)', 30.328214, 40.740643),
  ('durak', 'Otobüs Durağı (Sakarya Üniv. yolu)', 30.331746, 40.740747),
  ('durak', 'Otobüs Durağı (1. Ring Yolu)', 30.333835, 40.7429429),
  ('durak', 'Otobüs Durağı (Esentepe, Çeşme Sk.)', 30.301664, 40.750579),
  ('durak', 'Otobüs Durağı (Esentepe)', 30.304827, 40.748753),
  ('durak', 'Otobüs Durağı (Kemalpaşa, 137. Sk.)', 30.355842, 40.749877),
  ('durak', 'Otobüs Durağı (Kemalpaşa, Kanuni Sk.)', 30.359306, 40.749013),
  ('durak', 'Otobüs Durağı (Esentepe, Belediye Cd.)', 30.356381, 40.764268),
  ('durak', 'Serdivan Minibüsleri Durağı', 30.3457134, 40.7648188),
  ('durak', '165. Sokak Durağı-2', 30.363961, 40.755503),
  ('durak', 'Bağlar Caddesi-9', 30.36719, 40.758353),
  ('durak', 'Bağlar Caddesi-10', 30.366385, 40.758751),
  ('durak', 'Muhsin Yazıcıoğlu Bulvarı-9', 30.365349, 40.760062),
  ('durak', 'Minibüs Durağı (Bahçelievler, Selim Sk.)', 30.375672, 40.757385),
  ('durak', 'Otobüs Durağı (İstiklal, Kasım Paşa Cd.)', 30.363111, 40.771605),
  ('durak', 'Otobüs Durağı (İstiklal, Çark Cd.)', 30.380423, 40.773769),
  ('durak', 'Otobüs Durağı (Serdivan kuzey)', 30.374215, 40.780102),
  ('durak', 'Mithatpaşa Geçit', 30.377933, 40.75506),
  ('durak', 'Mithatpaşa Ortaokulu', 30.379805, 40.753804),
  ('durak', 'Otobüs Durağı (Mithatpaşa, Altınova Sk.)', 30.382195, 40.762264),
  ('durak', 'Otobüs Durağı (Mithatpaşa, İl Nüfus Md.)', 30.390245, 40.770459),
  ('durak', 'Otobüs Durağı (Şirinevler, 922. Sk.)', 30.386757, 40.756996),
  ('durak', 'Otobüs Durağı (Maltepe, Orhan Gazi Cd.)', 30.386344, 40.746125),
  ('durak', 'Otobüs Durağı (Maltepe Cd.)', 30.37554, 40.740688),
  ('durak', 'Otobüs Durağı (Maltepe, 532. Sk.)', 30.378558, 40.742825),
  ('durak', 'Minibüs Durakları (Maltepe Cd.)', 30.377299, 40.7356849),
  ('durak', 'Otobüs Durağı (Çukurahmediye, Sakarya Cd.)', 30.408362, 40.769864),
  ('spor', 'BLACK FİTNESS', 30.3548887, 40.748368),
  ('spor', 'Kampüs Fit Life', 30.3447407, 40.7461504),
  ('spor', 'Well Life Spa / Fitness Center', 30.3522691, 40.7510043),
  ('spor', 'KOLİPGYM Fitness Center', 30.3533526, 40.7593817),
  ('spor', 'FIT in CLUB', 30.3603442, 40.7627561),
  ('spor', 'Fittime', 30.3624378, 40.7636016),
  ('spor', 'Fitness Club Serdivan', 30.3608102, 40.7661588),
  ('spor', 'Sporada Fitness', 30.369441, 40.7629266),
  ('spor', 'The Life Spor Kompleksi', 30.3554075, 40.7730089),
  ('spor', 'Nox Fit Center', 30.3796592, 40.7723784),
  ('spor', 'Balance Fitness Center', 30.4111578, 40.749127),
  ('spor', 'Fitness Club Reloaded', 30.3949501, 40.7721903),
  ('spor', 'Geronimo Spor Center', 30.396179, 40.77257),
  ('spor', 'GYMCREW', 30.4024502, 40.7729082),
  ('spor', 'Queen Stüdyo Plus Adapazarı', 30.4090852, 40.7737018),
  ('spor', 'Atletic Spor Center', 30.398147, 40.778442),
  ('spor', 'Tatilya Men Spor Salonu', 30.396256, 40.7806722),
  ('kafe', 'Gotik Cafe', 30.3325749, 40.7401058),
  ('kafe', 'Lost Cafe', 30.332337, 40.7441041),
  ('kafe', 'Lumo Coffee Sakarya Kampüs', 30.3320156, 40.7442636),
  ('kafe', 'Coffy Sakarya Üniversite Kampüs', 30.3324232, 40.7441611),
  ('kafe', 'SAÜ Kafe Kitap Keyfi', 30.3352901, 40.7432397),
  ('kafe', 'Kampüs Cafe & Bistro', 30.3468838, 40.7474937),
  ('kafe', 'Kampüs Kalyan', 30.345663, 40.7461087),
  ('kafe', 'Tworoutes Coffee & Shop Serdivan', 30.3531528, 40.7479254),
  ('kafe', 'Quyiz Cafe & Restaurant', 30.355864, 40.7595029),
  ('kafe', 'Atalar Cafe', 30.3076969, 40.7404611),
  ('market', 'Kampüs Kalyan Market', 30.3449182, 40.7463117),
  ('market', 'Üçel Market', 30.3602987, 40.7653005),
  ('market', 'Sakmar Supermarket Serdivan', 30.3655591, 40.7592856),
  ('market', 'Hakikat Market', 30.3591982, 40.7354707),
  ('market', 'Essen Market', 30.352484, 40.7779756),
  ('market', 'Sultan Market', 30.3518378, 40.7784889)
)
INSERT INTO olanaklar (tur, ad, kaynak, geom)
SELECT y.tur, '[G] ' || y.ad, 'elle', ST_SetSRID(ST_MakePoint(y.lon, y.lat), 4326)
FROM yeni y
-- Aynı türden bir olanak 50 m içinde zaten varsa (OSM'de mevcutsa) tekrar ekleme
WHERE NOT EXISTS (
  SELECT 1 FROM olanaklar o
  WHERE o.tur = y.tur
    AND ST_DWithin(o.geom::geography, ST_SetSRID(ST_MakePoint(y.lon, y.lat), 4326)::geography, 50)
);

-- Kontrol: kaynağa ve türe göre sayılar
SELECT kaynak, tur, count(*) FROM olanaklar GROUP BY kaynak, tur ORDER BY kaynak, tur;
