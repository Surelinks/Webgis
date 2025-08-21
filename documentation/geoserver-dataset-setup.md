# GeoServer Configuration for Shapefile, GeoJSON, and CSV Datasets
## Flood Risk Ireland Academic Project

This guide provides step-by-step instructions for setting up GeoServer to work with your academic datasets including shapefiles, GeoJSON files, and CSV data with proper styling for the web mapping application.

---

## 📊 Dataset Types and GeoServer Configuration

### 1. Shapefile Integration

#### **Flood Risk Zones Shapefile**
```
Dataset: flood_risk_zones.shp
Attributes:
- OBJECTID (Integer)
- RISK_LEVEL (String): 'HIGH', 'MEDIUM', 'LOW'
- RETURN_PER (Integer): 10, 25, 100, 1000 years
- AREA_KM2 (Double)
- SOURCE (String): 'OPW', 'EPA'
- CONFIDENCE (String): 'High', 'Medium', 'Low'
```

**GeoServer Setup:**
1. **Create Workspace**: `ireland_flood_risk`
2. **Create Datastore**: 
   - Name: `flood_zones_shapefile`
   - Type: Shapefile
   - URL: `file:data/shapefiles/flood_risk_zones.shp`
3. **Publish Layer**: `flood_risk_zones`
4. **Apply Style**: `flood_risk_classification`

#### **Population Areas Shapefile**
```
Dataset: population_areas.shp  
Attributes:
- GEOGID (String): Electoral District ID
- AREA_NAME (String): Area name
- POPULATION (Integer): Total population
- POP_DENSITY (Double): People per km²
- AREA_KM2 (Double): Area in square kilometers
- COUNTY (String): County name
- HOUSEHOLDS (Integer): Number of households
```

**GeoServer Setup:**
1. **Create Datastore**: 
   - Name: `population_shapefile`
   - Type: Shapefile
   - URL: `file:data/shapefiles/population_areas.shp`
2. **Publish Layer**: `population_areas`
3. **Apply Style**: `population_choropleth`

### 2. GeoJSON Integration

#### **Administrative Boundaries GeoJSON**
```
Dataset: admin_boundaries.geojson
Properties:
- county_id (String)
- county_name (String)
- province (String)
- area_km2 (Number)
- perimeter_km (Number)
```

**GeoServer Setup:**
1. **Create Datastore**:
   - Name: `boundaries_geojson`
   - Type: GeoJSON
   - URL: `file:data/geojson/admin_boundaries.geojson`
2. **Publish Layer**: `admin_boundaries`
3. **Apply Style**: `administrative_outline`

### 3. CSV with Coordinates Integration

#### **Population Points CSV**
```
Dataset: population_points.csv
Columns:
- longitude (Double): WGS84 longitude
- latitude (Double): WGS84 latitude  
- settlement_name (String)
- population (Integer)
- urban_rural (String): 'Urban', 'Rural'
- county (String)
```

**GeoServer Setup:**
1. **Create Datastore**:
   - Name: `population_csv`
   - Type: CSV
   - URL: `file:data/csv/population_points.csv`
2. **Configure Geometry**:
   - X Column: `longitude`
   - Y Column: `latitude`
   - CRS: `EPSG:4326`
3. **Publish Layer**: `population_points`

---

## 🎨 SLD Styling Configuration

### 1. Flood Risk Classification Style (`flood_risk_classification.sld`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0" 
  xmlns="http://www.opengis.net/sld" 
  xmlns:ogc="http://www.opengis.net/ogc"
  xmlns:xlink="http://www.w3.org/1999/xlink" 
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  
  <NamedLayer>
    <Name>flood_risk_zones</Name>
    <UserStyle>
      <Title>Flood Risk Classification</Title>
      <Abstract>Categorized flood risk zones by severity</Abstract>
      
      <FeatureTypeStyle>
        <!-- High Risk Zones -->
        <Rule>
          <Name>High Risk</Name>
          <Title>High Flood Risk</Title>
          <ogc:Filter>
            <ogc:PropertyIsEqualTo>
              <ogc:PropertyName>RISK_LEVEL</ogc:PropertyName>
              <ogc:Literal>HIGH</ogc:Literal>
            </ogc:PropertyIsEqualTo>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#d63031</CssParameter>
              <CssParameter name="fill-opacity">0.7</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#a71e1e</CssParameter>
              <CssParameter name="stroke-width">2</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
        
        <!-- Medium Risk Zones -->
        <Rule>
          <Name>Medium Risk</Name>
          <Title>Medium Flood Risk</Title>
          <ogc:Filter>
            <ogc:PropertyIsEqualTo>
              <ogc:PropertyName>RISK_LEVEL</ogc:PropertyName>
              <ogc:Literal>MEDIUM</ogc:Literal>
            </ogc:PropertyIsEqualTo>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#e17055</CssParameter>
              <CssParameter name="fill-opacity">0.6</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#b85a42</CssParameter>
              <CssParameter name="stroke-width">1.5</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
        
        <!-- Low Risk Zones -->
        <Rule>
          <Name>Low Risk</Name>
          <Title>Low Flood Risk</Title>
          <ogc:Filter>
            <ogc:PropertyIsEqualTo>
              <ogc:PropertyName>RISK_LEVEL</ogc:PropertyName>
              <ogc:Literal>LOW</ogc:Literal>
            </ogc:PropertyIsEqualTo>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#fdcb6e</CssParameter>
              <CssParameter name="fill-opacity">0.5</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#d4a549</CssParameter>
              <CssParameter name="stroke-width">1</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
      </FeatureTypeStyle>
    </UserStyle>
  </NamedLayer>
</StyledLayerDescriptor>
```

### 2. Population Density Choropleth Style (`population_choropleth.sld`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0" 
  xmlns="http://www.opengis.net/sld" 
  xmlns:ogc="http://www.opengis.net/ogc">
  
  <NamedLayer>
    <Name>population_areas</Name>
    <UserStyle>
      <Title>Population Density Choropleth</Title>
      <Abstract>Population density per square kilometer</Abstract>
      
      <FeatureTypeStyle>
        <!-- High Density (>1000 per km²) -->
        <Rule>
          <Name>High Density</Name>
          <Title>High Density (&gt;1000/km²)</Title>
          <ogc:Filter>
            <ogc:PropertyIsGreaterThan>
              <ogc:PropertyName>POP_DENSITY</ogc:PropertyName>
              <ogc:Literal>1000</ogc:Literal>
            </ogc:PropertyIsGreaterThan>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#6c5ce7</CssParameter>
              <CssParameter name="fill-opacity">0.8</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#5443c7</CssParameter>
              <CssParameter name="stroke-width">1</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
        
        <!-- Medium Density (100-1000 per km²) -->
        <Rule>
          <Name>Medium Density</Name>
          <Title>Medium Density (100-1000/km²)</Title>
          <ogc:Filter>
            <ogc:And>
              <ogc:PropertyIsGreaterThan>
                <ogc:PropertyName>POP_DENSITY</ogc:PropertyName>
                <ogc:Literal>100</ogc:Literal>
              </ogc:PropertyIsGreaterThan>
              <ogc:PropertyIsLessThanOrEqualTo>
                <ogc:PropertyName>POP_DENSITY</ogc:PropertyName>
                <ogc:Literal>1000</ogc:Literal>
              </ogc:PropertyIsLessThanOrEqualTo>
            </ogc:And>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#74b9ff</CssParameter>
              <CssParameter name="fill-opacity">0.7</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#5b9bd5</CssParameter>
              <CssParameter name="stroke-width">1</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
        
        <!-- Low Density (<100 per km²) -->
        <Rule>
          <Name>Low Density</Name>
          <Title>Low Density (&lt;100/km²)</Title>
          <ogc:Filter>
            <ogc:PropertyIsLessThanOrEqualTo>
              <ogc:PropertyName>POP_DENSITY</ogc:PropertyName>
              <ogc:Literal>100</ogc:Literal>
            </ogc:PropertyIsLessThanOrEqualTo>
          </ogc:Filter>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#00cec9</CssParameter>
              <CssParameter name="fill-opacity">0.6</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#00a5a0</CssParameter>
              <CssParameter name="stroke-width">1</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
      </FeatureTypeStyle>
    </UserStyle>
  </NamedLayer>
</StyledLayerDescriptor>
```

### 3. Administrative Boundaries Style (`administrative_outline.sld`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0" 
  xmlns="http://www.opengis.net/sld" 
  xmlns:ogc="http://www.opengis.net/ogc">
  
  <NamedLayer>
    <Name>admin_boundaries</Name>
    <UserStyle>
      <Title>Administrative Boundaries</Title>
      <Abstract>County and electoral district boundaries</Abstract>
      
      <FeatureTypeStyle>
        <Rule>
          <Name>County Boundaries</Name>
          <Title>County Boundaries</Title>
          <PolygonSymbolizer>
            <Fill>
              <CssParameter name="fill">#2d3436</CssParameter>
              <CssParameter name="fill-opacity">0.1</CssParameter>
            </Fill>
            <Stroke>
              <CssParameter name="stroke">#2d3436</CssParameter>
              <CssParameter name="stroke-width">2</CssParameter>
              <CssParameter name="stroke-dasharray">5 5</CssParameter>
            </Stroke>
          </PolygonSymbolizer>
        </Rule>
      </FeatureTypeStyle>
    </UserStyle>
  </NamedLayer>
</StyledLayerDescriptor>
```

---

## 🔧 GeoServer Configuration Steps

### Step 1: Upload Datasets

#### **File Upload Structure:**
```
/opt/geoserver/data_dir/data/
├── shapefiles/
│   ├── flood_risk_zones.shp
│   ├── flood_risk_zones.shx
│   ├── flood_risk_zones.dbf
│   ├── flood_risk_zones.prj
│   ├── population_areas.shp
│   ├── population_areas.shx
│   ├── population_areas.dbf
│   └── population_areas.prj
├── geojson/
│   └── admin_boundaries.geojson
└── csv/
    └── population_points.csv
```

#### **Upload Commands (via SCP):**
```bash
# Upload to EC2 instance
scp -i your-key.pem flood_risk_zones.* ec2-user@your-ec2-ip:/tmp/
scp -i your-key.pem population_areas.* ec2-user@your-ec2-ip:/tmp/
scp -i your-key.pem admin_boundaries.geojson ec2-user@your-ec2-ip:/tmp/

# Move to GeoServer data directory
sudo mv /tmp/flood_risk_zones.* /opt/geoserver/data_dir/data/shapefiles/
sudo mv /tmp/population_areas.* /opt/geoserver/data_dir/data/shapefiles/
sudo mv /tmp/admin_boundaries.geojson /opt/geoserver/data_dir/data/geojson/

# Set proper permissions
sudo chown -R tomcat9:tomcat9 /opt/geoserver/data_dir/data/
```

### Step 2: Create Workspace and Datastores

#### **Via GeoServer Admin Interface:**

1. **Access GeoServer Admin**: `http://your-ec2-ip:8080/geoserver`
2. **Login**: admin / [your-password]
3. **Create Workspace**:
   - Name: `ireland_flood_risk`
   - Namespace URI: `http://www.ireland-flood-risk.ie`
   - Default: ✓

4. **Create Datastores**:

   **Shapefile Datastore:**
   - Workspace: `ireland_flood_risk`
   - Type: Shapefile
   - Name: `flood_zones_shapefile`
   - URL: `file:data/shapefiles/flood_risk_zones.shp`

   **GeoJSON Datastore:**
   - Workspace: `ireland_flood_risk`
   - Type: GeoJSON
   - Name: `boundaries_geojson`
   - URL: `file:data/geojson/admin_boundaries.geojson`

   **CSV Datastore:**
   - Workspace: `ireland_flood_risk`
   - Type: CSV
   - Name: `population_csv`
   - URL: `file:data/csv/population_points.csv`

### Step 3: Publish Layers

#### **Layer Configuration:**

1. **Flood Risk Zones Layer**:
   - Name: `flood_risk_zones`
   - Title: `Ireland Flood Risk Zones`
   - Abstract: `Flood hazard zones classified by risk level`
   - Keywords: `flood, risk, Ireland, hazard`
   - SRS: `EPSG:4326`
   - Bounding Box: Calculate from data
   - Style: `flood_risk_classification`

2. **Population Areas Layer**:
   - Name: `population_areas`
   - Title: `Ireland Population Density`
   - Abstract: `Population density by electoral district`
   - Keywords: `population, density, Ireland, census`
   - SRS: `EPSG:4326`
   - Style: `population_choropleth`

### Step 4: Upload and Apply Styles

#### **Upload SLD Files:**

1. **Navigate to Styles** in GeoServer Admin
2. **Add New Style**:
   - Name: `flood_risk_classification`
   - Workspace: `ireland_flood_risk`
   - Format: SLD
   - Upload: `flood_risk_classification.sld`

3. **Repeat for all styles**:
   - `population_choropleth.sld`
   - `administrative_outline.sld`

#### **Apply Styles to Layers:**

1. **Edit each layer**
2. **Publishing tab** → Default Style
3. **Select appropriate style** from dropdown
4. **Save**

---

## 🧪 Testing and Validation

### WMS Testing URLs

```bash
# GetCapabilities
http://your-ec2-ip:8080/geoserver/ireland_flood_risk/wms?service=WMS&version=1.1.0&request=GetCapabilities

# GetMap - Flood Zones
http://your-ec2-ip:8080/geoserver/ireland_flood_risk/wms?service=WMS&version=1.1.0&request=GetMap&layers=ireland_flood_risk:flood_risk_zones&styles=&bbox=-10.5,51.4,-6.0,55.4&width=512&height=512&srs=EPSG:4326&format=image/png

# GetMap - Population  
http://your-ec2-ip:8080/geoserver/ireland_flood_risk/wms?service=WMS&version=1.1.0&request=GetMap&layers=ireland_flood_risk:population_areas&styles=&bbox=-10.5,51.4,-6.0,55.4&width=512&height=512&srs=EPSG:4326&format=image/png
```

### WFS Testing URLs

```bash
# GetCapabilities
http://your-ec2-ip:8080/geoserver/ireland_flood_risk/wfs?service=WFS&version=1.0.0&request=GetCapabilities

# GetFeature - Population Areas
http://your-ec2-ip:8080/geoserver/ireland_flood_risk/wfs?service=WFS&version=1.0.0&request=GetFeature&typeName=ireland_flood_risk:population_areas&outputFormat=application/json&maxFeatures=10
```

---

## 🔗 Integration with Web Application

### Updated JavaScript Configuration

Update your `main.js` file with the correct layer names:

```javascript
const CONFIG = {
    GEOSERVER: {
        BASE_URL: 'http://your-ec2-ip:8080/geoserver',
        WORKSPACE: 'ireland_flood_risk',
        
        DATASETS: {
            FLOOD_ZONES: {
                LAYER_NAME: 'ireland_flood_risk:flood_risk_zones',
                STYLE_NAME: 'flood_risk_classification',
                SOURCE_TYPE: 'shapefile',
                GEOMETRY_TYPE: 'polygon'
            },
            POPULATION: {
                LAYER_NAME: 'ireland_flood_risk:population_areas', 
                STYLE_NAME: 'population_choropleth',
                SOURCE_TYPE: 'shapefile',
                GEOMETRY_TYPE: 'polygon'
            },
            BOUNDARIES: {
                LAYER_NAME: 'ireland_flood_risk:admin_boundaries',
                STYLE_NAME: 'administrative_outline',
                SOURCE_TYPE: 'geojson',
                GEOMETRY_TYPE: 'polygon'
            }
        }
    }
};
```

---

## 📊 Data Source Recommendations

### Irish Open Data Sources

1. **Flood Risk Data**:
   - **OPW National Flood Hazard Mapping**: [floodinfo.ie](http://www.floodinfo.ie)
   - **Format**: Shapefile download
   - **License**: Open Government License

2. **Population Data**:
   - **CSO Census 2022**: [cso.ie](https://www.cso.ie/en/census/)
   - **Format**: CSV or Shapefile
   - **Resolution**: Small Areas / Electoral Districts

3. **Administrative Boundaries**:
   - **OSI Ireland**: [osi.ie](https://www.osi.ie/)
   - **Format**: Shapefile
   - **License**: Public Sector Information License

4. **Additional Context Layers**:
   - **River Network**: EPA Ireland
   - **Urban Areas**: CSO Ireland
   - **Transport Network**: OSI Ireland

---

## 🚀 Performance Optimization

### GeoServer Optimization

1. **Enable Tile Caching**:
   - Install GeoWebCache
   - Configure tile layers for frequently accessed data
   - Set appropriate cache expiry times

2. **Spatial Indexing**:
   - Ensure shapefiles have spatial indexes
   - For large datasets, consider PostGIS conversion

3. **Image Optimization**:
   - Use PNG8 for simple classification
   - Enable JPEG for satellite imagery
   - Configure compression levels

### Data Optimization

1. **Generalization**:
   ```bash
   # Simplify geometries for web display
   ogr2ogr -simplify 0.001 simplified_boundaries.shp original_boundaries.shp
   ```

2. **Attribute Selection**:
   ```bash
   # Keep only necessary attributes
   ogr2ogr -select "RISK_LEVEL,AREA_KM2" flood_zones_web.shp flood_zones_full.shp
   ```

---

## 🐛 Troubleshooting

### Common Issues

1. **Projection Problems**:
   - Ensure all datasets use consistent CRS
   - Irish data typically in ITM (EPSG:2157) or WGS84 (EPSG:4326)

2. **Style Not Displaying**:
   - Check attribute names match SLD filters
   - Verify data types (String vs Integer)
   - Test style with simple features first

3. **Large File Performance**:
   - Consider tiling for large datasets
   - Use appropriate zoom-level restrictions
   - Implement feature generalization

4. **CORS Issues**:
   ```xml
   <!-- Add to GeoServer web.xml -->
   <filter>
     <filter-name>CorsFilter</filter-name>
     <filter-class>org.apache.catalina.filters.CorsFilter</filter-class>
     <init-param>
       <param-name>cors.allowed.origins</param-name>
       <param-value>*</param-value>
     </init-param>
   </filter>
   ```

This comprehensive setup ensures your academic project properly integrates shapefiles, GeoJSON, and CSV datasets with professional GeoServer styling for the web mapping application.
