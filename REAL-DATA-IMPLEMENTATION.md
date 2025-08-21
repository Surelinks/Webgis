# Real Data Implementation Guide
# Flood Risk Ireland - EC2 GeoServer Setup

This guide walks you through downloading real Irish datasets and configuring your EC2 instance for the complete GIS web mapping project.

## 🎯 Phase 1: Dataset Acquisition

### 1. Flood Risk Data (Office of Public Works - OPW)

#### **Primary Source - Flood Maps:**
```bash
# Create local data directory
mkdir -p ~/flood_data/original
cd ~/flood_data/original

# Download National Flood Hazard Mapping
# Note: These URLs are examples - check current OPW/floodinfo.ie for actual data
wget "http://www.floodinfo.ie/ftp/NFHM/FloodMaps_Shapefiles.zip"
wget "http://www.floodinfo.ie/ftp/NFHM/PFRA_FloodMaps.zip"

# Alternative: Floodinfo.ie WMS/WFS Services
# Use these if direct download isn't available:
# WMS: http://flood.ie/geoserver/wms
# WFS: http://flood.ie/geoserver/wfs
```

#### **Processing Flood Data:**
```bash
# Extract and organize
unzip FloodMaps_Shapefiles.zip -d flood_zones/
unzip PFRA_FloodMaps.zip -d pfra_zones/

# Standardize attributes for GeoServer
ogr2ogr -f "ESRI Shapefile" flood_risk_standardized.shp flood_zones.shp \
    -sql "SELECT *,
          CASE 
              WHEN AEP_LABEL = '10% AEP' THEN 'HIGH'
              WHEN AEP_LABEL = '1% AEP' THEN 'MEDIUM'
              WHEN AEP_LABEL = '0.1% AEP' THEN 'LOW'
              ELSE 'UNKNOWN'
          END as RISK_LEVEL,
          CASE
              WHEN AEP_LABEL = '10% AEP' THEN 10
              WHEN AEP_LABEL = '1% AEP' THEN 100
              WHEN AEP_LABEL = '0.1% AEP' THEN 1000
              ELSE 999
          END as RETURN_PER
          FROM flood_zones" \
    -t_srs EPSG:4326
```

### 2. Population Data (Central Statistics Office - CSO)

#### **Census 2022 Small Areas:**
```bash
# Download Census 2022 data
mkdir -p ~/flood_data/population
cd ~/flood_data/population

# Small Area Boundaries (Geographic)
wget "https://www.cso.ie/en/media/csoie/census/census2022/boundarymaps/2022_small_areas_generalised_20m.zip"

# Population Statistics (Tables)
wget "https://www.cso.ie/en/media/csoie/census/census2022/EA011_20220519.csv"
wget "https://www.cso.ie/en/media/csoie/census/census2022/EA010_20220519.csv"

# Process data
unzip 2022_small_areas_generalised_20m.zip
```

#### **Join Population to Boundaries:**
```bash
# Create comprehensive population dataset
ogr2ogr -f "ESRI Shapefile" population_density.shp Small_Areas_2022_generalised_20m.shp \
    -sql "SELECT sa.*, 
          COALESCE(pop.Total_Pop, 0) as POPULATION,
          COALESCE(pop.Total_HH, 0) as HOUSEHOLDS,
          COALESCE(pop.Total_Pop / (ST_Area(sa.geometry) / 1000000), 0) as POP_DENSITY,
          sa.COUNTYNAME as COUNTY
          FROM Small_Areas_2022_generalised_20m sa 
          LEFT JOIN 'EA011_20220519.csv'.population pop 
          ON sa.SMALL_AREA = pop.GEOGID" \
    -t_srs EPSG:4326
```

### 3. Administrative Boundaries (Ordnance Survey Ireland - OSI)

#### **County and Province Boundaries:**
```bash
mkdir -p ~/flood_data/boundaries
cd ~/flood_data/boundaries

# Download from OSI Open Data
wget "https://data-osi.opendata.arcgis.com/api/download/v1/items/f99b7c92b02f42a8b7b2c95b83d04e9c/shapefile?layers=0" -O counties.zip
wget "https://data-osi.opendata.arcgis.com/api/download/v1/items/6a1b40cdd6f64dcba8e4ca9b0a45c3ec/shapefile?layers=0" -O provinces.zip

unzip counties.zip -d counties/
unzip provinces.zip -d provinces/

# Standardize
ogr2ogr -f "GeoJSON" admin_boundaries.geojson counties/County.shp \
    -select "COUNTYNAME,PROVINCE" -t_srs EPSG:4326
```

### 4. Context Layers (EPA & OSI)

#### **River Network:**
```bash
mkdir -p ~/flood_data/context
cd ~/flood_data/context

# EPA River Network
wget "https://gis.epa.ie/downloads/water/WaterFrameworkDirectiveRiverWaterBodies.zip"
unzip WaterFrameworkDirectiveRiverWaterBodies.zip

# Filter major rivers
ogr2ogr -f "ESRI Shapefile" major_rivers.shp RiverWaterBodies.shp \
    -where "RW_Type = 'River' AND Order_ >= 4" -t_srs EPSG:4326
```

## 🏗️ Phase 2: EC2 Instance Configuration

### 1. Connect to Your EC2 Instance

```bash
# From your local machine (adjust key path and IP)
ssh -i "your-key.pem" ec2-user@your-ec2-ip

# Update system
sudo yum update -y
```

### 2. Install GeoServer and Dependencies

```bash
# Install Java 11 (required for GeoServer)
sudo yum install -y java-11-openjdk java-11-openjdk-devel

# Install Tomcat 9
sudo yum install -y tomcat

# Download and install GeoServer
cd /tmp
wget "https://sourceforge.net/projects/geoserver/files/GeoServer/2.24.1/geoserver-2.24.1-war.zip"
unzip geoserver-2.24.1-war.zip
sudo cp geoserver.war /var/lib/tomcat/webapps/

# Start services
sudo systemctl enable tomcat
sudo systemctl start tomcat

# Create GeoServer data directory
sudo mkdir -p /opt/geoserver/data_dir
sudo chown -R tomcat:tomcat /opt/geoserver/
```

### 3. Configure GeoServer Environment

```bash
# Set GeoServer data directory
sudo tee /etc/tomcat/conf/catalina.properties << EOF
GEOSERVER_DATA_DIR=/opt/geoserver/data_dir
JAVA_OPTS="-Xmx2048m -XX:MaxPermSize=256m -Djava.awt.headless=true"
EOF

# Restart Tomcat
sudo systemctl restart tomcat

# Wait for deployment and check
sleep 60
curl http://localhost:8080/geoserver/web/
```

### 4. Upload Your Data

```bash
# Create data directories
sudo mkdir -p /opt/geoserver/data_dir/data/{shapefiles,geojson,csv}
sudo chown -R tomcat:tomcat /opt/geoserver/data_dir/
```

#### **From Local Machine - Upload Data:**
```powershell
# From your Windows machine, upload processed data
# Replace YOUR_EC2_IP and PATH_TO_KEY with your actual values

$EC2_IP = "YOUR_EC2_IP"
$KEY_PATH = "PATH_TO_YOUR_KEY.pem"

# Upload flood risk data
scp -i $KEY_PATH flood_data/flood_risk_standardized.* ec2-user@${EC2_IP}:/tmp/

# Upload population data  
scp -i $KEY_PATH flood_data/population_density.* ec2-user@${EC2_IP}:/tmp/

# Upload boundaries
scp -i $KEY_PATH flood_data/admin_boundaries.geojson ec2-user@${EC2_IP}:/tmp/

# Upload context layers
scp -i $KEY_PATH flood_data/major_rivers.* ec2-user@${EC2_IP}:/tmp/
```

#### **On EC2 - Move to GeoServer:**
```bash
# Move uploaded files to GeoServer data directory
sudo mv /tmp/flood_risk_standardized.* /opt/geoserver/data_dir/data/shapefiles/
sudo mv /tmp/population_density.* /opt/geoserver/data_dir/data/shapefiles/
sudo mv /tmp/admin_boundaries.geojson /opt/geoserver/data_dir/data/geojson/
sudo mv /tmp/major_rivers.* /opt/geoserver/data_dir/data/shapefiles/

# Set permissions
sudo chown -R tomcat:tomcat /opt/geoserver/data_dir/
```

## 🎨 Phase 3: GeoServer Configuration

### 1. Access GeoServer Admin

```
URL: http://YOUR_EC2_IP:8080/geoserver/web/
Username: admin
Password: geoserver (change this immediately!)
```

### 2. Create Workspace

1. Navigate to **Workspaces** → **Add new workspace**
2. Set:
   - **Name**: `flood_risk_ireland`
   - **Namespace URI**: `http://floodrisk.ie/gis`
   - **Default**: ✓

### 3. Add Data Stores

#### **Flood Risk Shapefile:**
1. **Data** → **Stores** → **Add new Store** → **Shapefile**
2. Set:
   - **Workspace**: `flood_risk_ireland`
   - **Data Source Name**: `flood_zones`
   - **Shapefile location**: `file:data/shapefiles/flood_risk_standardized.shp`

#### **Population Shapefile:**
1. **Data** → **Stores** → **Add new Store** → **Shapefile** 
2. Set:
   - **Workspace**: `flood_risk_ireland`
   - **Data Source Name**: `population_areas`
   - **Shapefile location**: `file:data/shapefiles/population_density.shp`

### 4. Create Layers

#### **Flood Risk Layer:**
1. **Data** → **Layers** → **Add a new layer**
2. Select `flood_risk_ireland:flood_zones`
3. **Publish** → Configure:
   - **Name**: `flood_zones`
   - **Title**: `Flood Risk Zones`
   - **Abstract**: `Flood hazard zones for Ireland showing risk levels`
   - **SRS**: `EPSG:4326`
   - **Bounding Boxes**: Compute from data

#### **Population Layer:**
1. **Data** → **Layers** → **Add a new layer**
2. Select `flood_risk_ireland:population_areas`
3. **Publish** → Configure:
   - **Name**: `population_density`
   - **Title**: `Population Density`
   - **Abstract**: `Census 2022 population density by small areas`

### 5. Apply SLD Styles

#### **Upload Flood Risk Style:**
1. **Data** → **Styles** → **Add a new style**
2. **Name**: `flood_risk_style`
3. **Workspace**: `flood_risk_ireland`
4. Copy the SLD content from your project's `flood_risk_style.sld`

#### **Upload Population Style:**
1. **Data** → **Styles** → **Add a new style**
2. **Name**: `population_style` 
3. **Workspace**: `flood_risk_ireland`
4. Copy the SLD content from your project's `population_style.sld`

#### **Apply Styles to Layers:**
1. **Data** → **Layers** → Select layer
2. **Publishing** tab → **Default Style**: Select your custom style
3. **Save**

## 🌐 Phase 4: Update Web Application

### 1. Update WMS Configuration

Edit your `main.js` file to point to your EC2 GeoServer:

```javascript
// Update this configuration object in main.js
const CONFIG = {
    geoserver: {
        baseUrl: 'http://YOUR_EC2_IP:8080/geoserver',
        workspace: 'flood_risk_ireland',
        // ... rest of config
    }
    // ... rest of configuration
};
```

### 2. Test Layer Loading

```bash
# Test WMS capabilities
curl "http://YOUR_EC2_IP:8080/geoserver/flood_risk_ireland/wms?service=WMS&version=1.1.0&request=GetCapabilities"

# Test specific layer
curl "http://YOUR_EC2_IP:8080/geoserver/flood_risk_ireland/wms?service=WMS&version=1.1.1&request=GetMap&layers=flood_risk_ireland:flood_zones&styles=&bbox=-10.5,51.2,-5.5,55.5&width=512&height=512&srs=EPSG:4326&format=image/png"
```

## 🔒 Phase 5: Security Configuration

### 1. Configure Security Groups

Ensure your EC2 security group allows:
- **Port 22**: SSH access (your IP only)
- **Port 8080**: GeoServer access (temporary - move to 80/443 later)
- **Port 80/443**: Web traffic (for production)

### 2. Change Default Passwords

1. GeoServer admin password
2. Any database passwords
3. EC2 instance security

### 3. Configure SSL (Production)

```bash
# Install Let's Encrypt (optional)
sudo yum install -y certbot

# Get certificate for your domain
sudo certbot certonly --standalone -d your-domain.com
```

## 📊 Phase 6: Testing and Validation

### 1. GeoServer Health Check

```bash
# Check GeoServer status
curl -u admin:newpassword "http://YOUR_EC2_IP:8080/geoserver/rest/about/status.json"

# List workspaces
curl -u admin:newpassword "http://YOUR_EC2_IP:8080/geoserver/rest/workspaces.json"

# List layers
curl -u admin:newpassword "http://YOUR_EC2_IP:8080/geoserver/rest/layers.json"
```

### 2. Web Application Test

1. Update your local `main.js` with EC2 IP
2. Test your web application: `http://localhost:8000`
3. Verify both layers load with real data
4. Check styling appears correctly

### 3. Performance Testing

```bash
# Test concurrent requests
for i in {1..10}; do
    curl -s "http://YOUR_EC2_IP:8080/geoserver/flood_risk_ireland/wms?service=WMS&version=1.1.1&request=GetMap&layers=flood_risk_ireland:flood_zones&styles=&bbox=-10.5,51.2,-5.5,55.5&width=256&height=256&srs=EPSG:4326&format=image/png" > /dev/null &
done
wait
```

## 🚀 Phase 7: Production Deployment

### 1. Deploy Web Application to S3

```powershell
# From your local machine
aws s3 sync . s3://your-bucket-name --exclude "data/*" --exclude ".git/*"
```

### 2. Configure CloudFront

Use your `aws-setup.ps1` script to set up CloudFront distribution.

### 3. Update Domain Configuration

Point your domain to CloudFront distribution.

## 🎯 Next Steps Checklist

- [ ] Download real Irish datasets
- [ ] Configure EC2 GeoServer
- [ ] Upload and configure data layers
- [ ] Apply custom SLD styling
- [ ] Update web application configuration
- [ ] Test with real data
- [ ] Deploy to production
- [ ] Complete academic documentation

This implementation guide provides you with a complete pathway from your current development environment to a fully functional GIS web application with real Irish flood risk and population data!
