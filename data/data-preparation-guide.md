# Data Preparation Script for GeoServer Integration
# Flood Risk Ireland Academic Project

This script helps prepare your shapefile, GeoJSON, and CSV datasets for GeoServer integration.

## 📁 Required Dataset Structure

### Expected File Organization:
```
project_data/
├── flood_risk/
│   ├── flood_zones.shp
│   ├── flood_zones.shx  
│   ├── flood_zones.dbf
│   ├── flood_zones.prj
│   └── flood_zones.cpg
├── population/
│   ├── population_areas.shp
│   ├── population_areas.shx
│   ├── population_areas.dbf
│   ├── population_areas.prj
│   └── population_points.csv
├── boundaries/
│   ├── admin_boundaries.shp (or .geojson)
│   └── counties.geojson
└── context/
    └── rivers.shp
```

## 🔧 Data Processing Commands

### 1. Flood Risk Data Processing

#### **Download OPW Data:**
```bash
# Example download from OPW (replace with actual URLs)
wget "http://www.floodinfo.ie/ftp/FloodMaps/FloodZones.zip"
unzip FloodZones.zip -d flood_risk/

# Verify projection (should be ITM - EPSG:2157 or WGS84 - EPSG:4326)
ogrinfo flood_risk/flood_zones.shp -so
```

#### **Attribute Standardization:**
```bash
# Rename/standardize attributes for consistency with SLD styles
ogr2ogr -f "ESRI Shapefile" flood_zones_standardized.shp flood_zones.shp \
    -sql "SELECT *, 
          CASE 
              WHEN risk_cat='High' THEN 'HIGH'
              WHEN risk_cat='Medium' THEN 'MEDIUM' 
              WHEN risk_cat='Low' THEN 'LOW'
              ELSE 'UNKNOWN'
          END as RISK_LEVEL,
          area_km2 as AREA_KM2,
          return_period as RETURN_PER
          FROM flood_zones"
```

#### **Project to WGS84 (if needed):**
```bash
# Convert from ITM to WGS84 for web mapping
ogr2ogr -f "ESRI Shapefile" -t_srs EPSG:4326 -s_srs EPSG:2157 \
    flood_zones_wgs84.shp flood_zones_itm.shp
```

### 2. Population Data Processing

#### **Download CSO Census Data:**
```bash
# Download Census 2022 Small Area Population Statistics
# (Replace with actual CSO download links)
wget "https://www.cso.ie/en/media/csoie/census/census2022/census2022smallareapopulation.csv"
wget "https://data.gov.ie/dataset/small-areas-boundaries.zip"

unzip small-areas-boundaries.zip -d population/
```

#### **Join Census Data to Boundaries:**
```bash
# Join population statistics to small area boundaries
ogr2ogr -f "ESRI Shapefile" population_areas.shp small_areas.shp \
    -sql "SELECT sa.*, pop.population, pop.households, 
          (pop.population / (ST_Area(sa.geometry) / 1000000)) as POP_DENSITY
          FROM small_areas sa 
          LEFT JOIN 'census_data.csv'.census_data pop 
          ON sa.SMALL_AREA = pop.small_area_id"
```

#### **Create Population Points CSV:**
```bash
# Extract centroids for point visualization
ogr2ogr -f "CSV" population_points.csv population_areas.shp \
    -lco GEOMETRY=AS_XY \
    -sql "SELECT ST_X(ST_Centroid(geometry)) as longitude,
          ST_Y(ST_Centroid(geometry)) as latitude,
          area_name, population, pop_density, county
          FROM population_areas 
          WHERE population > 0"
```

### 3. Administrative Boundaries

#### **Download OSI Boundaries:**
```bash
# Download from Ordnance Survey Ireland
wget "https://data-osi.opendata.arcgis.com/datasets/county-boundaries.zip"
unzip county-boundaries.zip -d boundaries/

# Convert to GeoJSON for web compatibility
ogr2ogr -f "GeoJSON" admin_boundaries.geojson county_boundaries.shp \
    -select "COUNTY,PROVINCE" -t_srs EPSG:4326
```

### 4. River Network (Context Layer)

#### **Download EPA Rivers:**
```bash
# Download river network from EPA Ireland
wget "https://gis.epa.ie/geonetwork/srv/api/records/rivers.zip"
unzip rivers.zip -d context/

# Filter major rivers only
ogr2ogr -f "ESRI Shapefile" major_rivers.shp rivers.shp \
    -where "stream_order >= 4" -t_srs EPSG:4326
```

## 🧹 Data Quality Checks

### Validation Script:
```bash
#!/bin/bash
# validate_data.sh - Check data quality before GeoServer upload

echo "=== Data Validation Report ==="

# Check flood zones
echo "1. Flood Risk Zones:"
ogrinfo flood_risk/flood_zones.shp -so | grep "Feature Count\|Geometry\|Layer SRS"
ogrinfo flood_risk/flood_zones.shp -sql "SELECT DISTINCT RISK_LEVEL FROM flood_zones"

# Check population data  
echo "2. Population Areas:"
ogrinfo population/population_areas.shp -so | grep "Feature Count\|Geometry\|Layer SRS"
ogrinfo population/population_areas.shp -sql "SELECT MIN(POP_DENSITY), MAX(POP_DENSITY), AVG(POP_DENSITY) FROM population_areas"

# Check boundaries
echo "3. Administrative Boundaries:"
ogrinfo boundaries/admin_boundaries.geojson -so | grep "Feature Count\|Geometry\|Layer SRS"

# Check for null geometries
echo "4. Geometry Validation:"
ogrinfo flood_risk/flood_zones.shp -sql "SELECT COUNT(*) FROM flood_zones WHERE geometry IS NULL"
ogrinfo population/population_areas.shp -sql "SELECT COUNT(*) FROM population_areas WHERE geometry IS NULL"

echo "=== Validation Complete ==="
```

## 📊 Attribute Requirements

### Required Attributes for Styling:

#### **Flood Zones (flood_zones.shp):**
```
- OBJECTID (Integer): Unique identifier
- RISK_LEVEL (String): 'HIGH', 'MEDIUM', 'LOW'
- RETURN_PER (Integer): Return period in years (10, 25, 100, 1000)
- AREA_KM2 (Double): Area in square kilometers  
- SOURCE (String): Data source ('OPW', 'EPA')
- CONFIDENCE (String): Confidence level ('High', 'Medium', 'Low')
```

#### **Population Areas (population_areas.shp):**
```
- GEOGID (String): Geographic identifier
- AREA_NAME (String): Electoral district/small area name
- POPULATION (Integer): Total population count
- POP_DENSITY (Double): Population per square kilometer
- AREA_KM2 (Double): Area in square kilometers
- COUNTY (String): County name
- HOUSEHOLDS (Integer): Number of households
```

#### **Population Points (population_points.csv):**
```
longitude,latitude,settlement_name,population,urban_rural,county
-6.2603,53.3498,"Dublin City Centre",125000,"Urban","Dublin"
-8.4756,51.8985,"Cork City",85000,"Urban","Cork"
```

## 🚀 Upload to GeoServer

### Automated Upload Script:
```bash
#!/bin/bash
# upload_to_geoserver.sh - Upload processed data to EC2 instance

EC2_HOST="your-ec2-ip"
KEY_FILE="your-key.pem"
GEOSERVER_DATA="/opt/geoserver/data_dir/data"

echo "Uploading datasets to GeoServer..."

# Create directories on server
ssh -i $KEY_FILE ec2-user@$EC2_HOST "sudo mkdir -p $GEOSERVER_DATA/{shapefiles,geojson,csv}"

# Upload shapefiles
echo "Uploading shapefiles..."
scp -i $KEY_FILE flood_risk/flood_zones.* ec2-user@$EC2_HOST:/tmp/
scp -i $KEY_FILE population/population_areas.* ec2-user@$EC2_HOST:/tmp/

# Upload GeoJSON
echo "Uploading GeoJSON files..."  
scp -i $KEY_FILE boundaries/admin_boundaries.geojson ec2-user@$EC2_HOST:/tmp/

# Upload CSV
echo "Uploading CSV files..."
scp -i $KEY_FILE population/population_points.csv ec2-user@$EC2_HOST:/tmp/

# Move files to GeoServer data directory
echo "Moving files to GeoServer data directory..."
ssh -i $KEY_FILE ec2-user@$EC2_HOST "
    sudo mv /tmp/flood_zones.* $GEOSERVER_DATA/shapefiles/
    sudo mv /tmp/population_areas.* $GEOSERVER_DATA/shapefiles/
    sudo mv /tmp/admin_boundaries.geojson $GEOSERVER_DATA/geojson/
    sudo mv /tmp/population_points.csv $GEOSERVER_DATA/csv/
    sudo chown -R tomcat9:tomcat9 $GEOSERVER_DATA/
"

echo "Upload complete! Files are ready for GeoServer configuration."
```

## 🎯 Testing and Verification

### Quick Test Commands:
```bash
# Test shapefile integrity
ogrinfo -checkgeom flood_zones.shp

# Test attribute consistency  
ogrinfo population_areas.shp -sql "SELECT COUNT(*) FROM population_areas WHERE POP_DENSITY IS NULL"

# Test projection
gdalsrsinfo -o proj4 flood_zones.prj

# Test GeoJSON validity
python -m json.tool admin_boundaries.geojson > /dev/null && echo "Valid GeoJSON"

# Test CSV format
head -5 population_points.csv
```

## ⚠️ Common Issues and Solutions

### 1. **Projection Mismatches:**
```bash
# Check all datasets use same projection
for file in *.shp; do
    echo "$file:"
    gdalsrsinfo -o epsg $(basename $file .shp).prj
done
```

### 2. **Attribute Name Issues:**
```bash
# Check attribute names match SLD requirements
ogrinfo flood_zones.shp -so | grep "RISK_LEVEL"
```

### 3. **Large File Optimization:**
```bash
# Simplify geometries for web display
ogr2ogr -simplify 0.001 simplified.shp original.shp
```

### 4. **Character Encoding:**
```bash
# Ensure proper encoding for international characters
ogr2ogr -lco ENCODING=UTF-8 output.shp input.shp
```

This data preparation workflow ensures your datasets are properly formatted and optimized for GeoServer integration with the web mapping application.
