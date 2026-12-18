<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0"
  xmlns="http://www.opengis.net/sld" xmlns:ogc="http://www.opengis.net/ogc">
 <NamedLayer><Name>izgara_skor</Name>
  <UserStyle><Title>Öğrenci Yaşam Skoru</Title>
   <FeatureTypeStyle>

    <Rule><Name>zayif</Name><Title>0 - 25 (zayıf)</Title>
     <ogc:Filter><ogc:PropertyIsLessThan>
       <ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>25</ogc:Literal>
     </ogc:PropertyIsLessThan></ogc:Filter>
     <PolygonSymbolizer>
      <Fill><CssParameter name="fill">#d7191c</CssParameter><CssParameter name="fill-opacity">0.6</CssParameter></Fill>
      <Stroke><CssParameter name="stroke">#ffffff</CssParameter><CssParameter name="stroke-width">0.3</CssParameter></Stroke>
     </PolygonSymbolizer>
    </Rule>

    <Rule><Name>orta_alti</Name><Title>25 - 50 (orta altı)</Title>
     <ogc:Filter><ogc:And>
       <ogc:PropertyIsGreaterThanOrEqualTo><ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>25</ogc:Literal></ogc:PropertyIsGreaterThanOrEqualTo>
       <ogc:PropertyIsLessThan><ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>50</ogc:Literal></ogc:PropertyIsLessThan>
     </ogc:And></ogc:Filter>
     <PolygonSymbolizer>
      <Fill><CssParameter name="fill">#fdae61</CssParameter><CssParameter name="fill-opacity">0.6</CssParameter></Fill>
      <Stroke><CssParameter name="stroke">#ffffff</CssParameter><CssParameter name="stroke-width">0.3</CssParameter></Stroke>
     </PolygonSymbolizer>
    </Rule>

    <Rule><Name>iyi</Name><Title>50 - 75 (iyi)</Title>
     <ogc:Filter><ogc:And>
       <ogc:PropertyIsGreaterThanOrEqualTo><ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>50</ogc:Literal></ogc:PropertyIsGreaterThanOrEqualTo>
       <ogc:PropertyIsLessThan><ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>75</ogc:Literal></ogc:PropertyIsLessThan>
     </ogc:And></ogc:Filter>
     <PolygonSymbolizer>
      <Fill><CssParameter name="fill">#a6d96a</CssParameter><CssParameter name="fill-opacity">0.6</CssParameter></Fill>
      <Stroke><CssParameter name="stroke">#ffffff</CssParameter><CssParameter name="stroke-width">0.3</CssParameter></Stroke>
     </PolygonSymbolizer>
    </Rule>

    <Rule><Name>cok_iyi</Name><Title>75 - 100 (çok iyi)</Title>
     <ogc:Filter><ogc:PropertyIsGreaterThanOrEqualTo>
       <ogc:PropertyName>skor</ogc:PropertyName><ogc:Literal>75</ogc:Literal>
     </ogc:PropertyIsGreaterThanOrEqualTo></ogc:Filter>
     <PolygonSymbolizer>
      <Fill><CssParameter name="fill">#1a9641</CssParameter><CssParameter name="fill-opacity">0.6</CssParameter></Fill>
      <Stroke><CssParameter name="stroke">#ffffff</CssParameter><CssParameter name="stroke-width">0.3</CssParameter></Stroke>
     </PolygonSymbolizer>
    </Rule>

   </FeatureTypeStyle>
  </UserStyle>
 </NamedLayer>
</StyledLayerDescriptor>