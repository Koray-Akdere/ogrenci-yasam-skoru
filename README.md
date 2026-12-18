# Sakarya'da Öğrenci Yaşam Skoru

BSM469 Coğrafi Bilgi Sistemlerine Giriş dönem projesi · Koray Akdere (B231210017)

Kampüs çevresinde ev arayan bir öğrenci için günlük ihtiyaçlara en yakın yerler neresi? Serdivan ve Adapazarı merkezindeki 40 mahalle 250 metrelik karelere bölündü ve her kareye durak, market, eczane, spor salonu, kafe ve parka yakınlığına göre 0–100 arası bir skor verildi. Sonuç GeoServer ile yayımlandı ve OpenLayers ile hazırlanan web haritasında incelenip filtrelenebiliyor.

![Web haritası: mahalle ortalamaları, skor ızgarası ve olanaklar](ekran/web_haritasi.jpg)

## Özet

| | |
| --- | --- |
| Çalışma alanı | Serdivan ve Adapazarı merkezi, 40 mahalle |
| Izgara | 250 m kareler, 1.592 hücre (1.402'si mahalle sınırları içinde) |
| Olanaklar | 846 nokta: 571 OpenStreetMap, 64 elle eklenen, 211 SAKUS durağı |
| Ortalama skor | 44,2 (yalnızca OSM verisiyle 35,5) |
| Skor ≥ 75 olan hücre | 411 |

## Mimari

```text
QGIS (QuickOSM, veri düzenleme)
   ↓
PostgreSQL 16 + PostGIS 3.4  (ızgara, mesafe, skor, mahalle özeti)
   ↓
GeoServer 2.26  (izgara_skor: WMS + SLD · mahalle_ozet, olanaklar: WFS)
   ↓
OpenLayers web sayfası  (tıklama bilgisi, lejant, CQL filtresi)
```

## Skor yöntemi

1. Çalışma alanı `ST_SquareGrid` ile EPSG:32636 (UTM 36N) sisteminde 250 m'lik karelere bölündü.
2. Her hücrenin merkezinden her olanak türüne en yakın mesafe `ST_Distance(...::geography)` ile metre cinsinden bulundu.
3. Mesafe puana çevrildi: 300 m'ye kadar 100 puan, 1.500 m ve ötesi 0 puan, arası doğrusal.
4. Puanlar ağırlıklarla toplandı: durak 0,30 · market 0,25 · eczane 0,15 · spor 0,15 · kafe 0,10 · park 0,05.
5. Mahalle ortalamaları `mahalle_ozet` VIEW'ında hesaplanır; hücre, merkezi hangi mahalledeyse oraya sayılır.

## Ekran görüntüleri

| | |
| --- | --- |
| ![QGIS'te mahalle ortalamaları](ekran/qgis_mahalle_ortalamalari.jpg) | ![CQL filtresi: durağa 500 m'den uzak, skoru 50'nin üstündeki hücreler](ekran/cql_durak_uzak.jpg) |
| QGIS'te mahalle ortalamaları | CQL filtresi: `d_durak > 500 AND skor > 50` |
| ![GeoServer katman önizlemesi](ekran/geoserver_onizleme.jpg) | ![QGIS'te elle eklenen kayıtlar](ekran/qgis_elle_eklenen.jpg) |
| GeoServer: SLD ile renklendirilmiş ızgara ve GetFeatureInfo | QGIS'te sayısallaştırılan kayıtlar |

## Klasörler

```text
sql/    Veri tabloları, ızgara, skor, mahalle özeti ve veri karşılaştırması (01–09)
veri/   OSM çevre verisini ve mahalle sınırlarını indirip SQL üreten Python betikleri
web/    OpenLayers web sayfası (index.html) ve olanak simgeleri
sld/    GeoServer stil dosyaları (ızgaranın skor renkleri)
ekran/  Ekran görüntüleri
```

## Çalıştırma

Ortam: Windows WSL2 üzerinde Ubuntu 24.04, PostgreSQL 16 + PostGIS 3.4, GeoServer 2.26.2, Python 3.

1. Veritabanını hazırla:
   ```bash
   sudo service postgresql start
   createdb -h localhost -U gis ogrenci_skor
   psql -h localhost -U gis -d ogrenci_skor -c "CREATE EXTENSION postgis;"
   ```
2. Çevre verisini ve mahalle sınırlarını indir (Overpass API'den `sql/06` ve `sql/08` dosyalarını üretir):
   ```bash
   python3 veri/osm_cevre.py
   python3 veri/mahalle_sinirlari.py
   ```
3. SQL dosyalarını şu sırayla çalıştır: `01 → 06 → 05 → (07) → 08 → 02 → 03 → 04 → 09`
   ```bash
   psql -h localhost -U gis -d ogrenci_skor -f sql/01_olanaklar.sql
   ```
4. GeoServer'da `ogrenci` çalışma alanını ve `postgis_ogrenci` PostGIS veri deposunu oluştur. `izgara_skor` (SLD ile), `mahalle_ozet` ve `olanaklar` katmanlarını yayımla. Web sayfası farklı porttan istek attığı için GeoServer'ın `web.xml` dosyasında CORS filtresini aç.
5. Web sayfasını başlat ve tarayıcıda `http://localhost:8000` adresini aç:
   ```bash
   cd web && python3 -m http.server 8000
   ```

**Not:** Belediyenin SAKUS haritasından alınan 211 durak (`sql/07_sakus_duraklar.sql`) açık veri olarak yayımlanmadığı için bu depoya konmadı. Bu adım atlanırsa sonuçlar raporda verilen "OSM + elle" değerleriyle aynı çıkar (ortalama skor 42,0).

## Veri kaynakları

- OpenStreetMap © OpenStreetMap katkıcıları, ODbL lisansı (QuickOSM ve Overpass API ile)
- Sakarya Büyükşehir Belediyesi SAKUS hat haritası (yalnızca kampüs hattı koridoru; depoda yok)
- Elle eklenen noktalar: Google Haritalar'a bakılarak QGIS'te sayısallaştırıldı
- Altlık: Esri World Imagery ve OpenStreetMap

## Yapay zekâ kullanımı

Projede Claude (Anthropic) kullanıldı. SQL sorgularının, SLD stilinin, web sayfasının ve Python betiklerinin ilk sürümlerini Claude yazdı. Konuyu ve çalışma alanını ben seçtim; kurulumları yaptım, komutları çalıştırdım, QGIS'te veriyi düzenleyip kayıt ekledim, sonuçları kontrol ettim ve hataları düzelttirdim. Ayrıntılar proje raporunun 8. bölümündedir.
