# Updated Main.js Configuration for Your Actual GeoServer Layers
# Based on your GeoServer screenshot - use this to update main.js

Write-Host "Updating main.js configuration with your actual layers..." -ForegroundColor Green

$mainJsConfig = @"
// Updated Configuration based on your actual GeoServer layers
const CONFIG = {
    GEOSERVER: {
        BASE_URL: 'http://34.245.84.2:8080/geoserver',
        WMS_URL: 'http://34.245.84.2:8080/geoserver/wms',
        WFS_URL: 'http://34.245.84.2:8080/geoserver/wfs'
    },
    
    // Your actual layers from GeoServer
    LAYERS: {
        // Primary flood risk analysis layers
        FLOOD_ZONES_PRIMARY: {
            NAME: 'Wicklow:flood_zone_b_cdp_2022_2028',
            TITLE: 'Wicklow Flood Zone B (CDP 2022-2028)',
            WMS: 'http://34.245.84.2:8080/geoserver/Wicklow/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Wicklow/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Wicklow:flood_zone_b_cdp_2022_2028&outputFormat=json'
        },
        
        // Rivers and waterways
        RIVERS_MAJOR: {
            NAME: 'Wicklow:major',
            TITLE: 'Major Rivers',
            WMS: 'http://34.245.84.2:8080/geoserver/Wicklow/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Wicklow/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Wicklow:major&outputFormat=json'
        },
        
        RIVERS_ALL: {
            NAME: 'Wicklow:rivers',
            TITLE: 'All Rivers',
            WMS: 'http://34.245.84.2:8080/geoserver/Wicklow/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Wicklow/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Wicklow:rivers&outputFormat=json'
        },
        
        // Population analysis
        POPULATION_WICKLOW: {
            NAME: 'Wicklow:sawithpopulation',
            TITLE: 'Wicklow Population Data',
            WMS: 'http://34.245.84.2:8080/geoserver/Wicklow/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Wicklow/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Wicklow:sawithpopulation&outputFormat=json'
        },
        
        // Boundary data
        COUNTY_BOUNDARY: {
            NAME: 'project:countyww',
            TITLE: 'County Wicklow Boundary',
            WMS: 'http://34.245.84.2:8080/geoserver/project/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/project/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=project:countyww&outputFormat=json'
        },
        
        // Advanced flood analysis layers
        MERGED_FLOOD_ZONES: {
            NAME: 'Floods:Merged_FloodZones_AB',
            TITLE: 'Merged Flood Zones A & B',
            WMS: 'http://34.245.84.2:8080/geoserver/Floods/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Merged_FloodZones_AB&outputFormat=json'
        },
        
        POPULATION_DENSITY: {
            NAME: 'Floods:Pop_density_Wicklow',
            TITLE: 'Population Density Analysis',
            WMS: 'http://34.245.84.2:8080/geoserver/Floods/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Pop_density_Wicklow&outputFormat=json'
        },
        
        // Population at risk analysis
        POP_FLOOD_ZONE_A: {
            NAME: 'Floods:Pop_within_flood_zones_A',
            TITLE: 'Population in Flood Zone A',
            WMS: 'http://34.245.84.2:8080/geoserver/Floods/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Pop_within_flood_zones_A&outputFormat=json'
        },
        
        POP_FLOOD_ZONE_B: {
            NAME: 'Floods:Pop_within_flood_zones_B',
            TITLE: 'Population in Flood Zone B',
            WMS: 'http://34.245.84.2:8080/geoserver/Floods/wms',
            WFS: 'http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Pop_within_flood_zones_B&outputFormat=json'
        }
    },
    
    // Layer groups for your web map
    LAYER_GROUPS: {
        BASE_LAYERS: ['project:countyww', 'Wicklow:rivers'],
        FLOOD_ANALYSIS: ['Floods:Merged_FloodZones_AB', 'Wicklow:flood_zone_b_cdp_2022_2028'],
        POPULATION_ANALYSIS: ['Floods:Pop_density_Wicklow', 'Wicklow:sawithpopulation'],
        RISK_ASSESSMENT: ['Floods:Pop_within_flood_zones_A', 'Floods:Pop_within_flood_zones_B']
    }
};

// Example Leaflet WMS layer creation
const createWMSLayer = (layerConfig, options = {}) => {
    return L.tileLayer.wms(layerConfig.WMS, {
        layers: layerConfig.NAME,
        format: 'image/png',
        transparent: true,
        attribution: 'GeoServer - Wicklow Flood Risk Analysis',
        ...options
    });
};

// Usage examples:
// const floodZones = createWMSLayer(CONFIG.LAYERS.MERGED_FLOOD_ZONES);
// const population = createWMSLayer(CONFIG.LAYERS.POPULATION_DENSITY);
// const rivers = createWMSLayer(CONFIG.LAYERS.RIVERS_ALL);
"@

# Save the configuration
$mainJsConfig | Out-File "C:\Users\Administrator\Desktop\updated-main-config.js" -Encoding UTF8

Write-Host "✅ Created updated configuration file!" -ForegroundColor Green
Write-Host ""
Write-Host "📁 Saved to: C:\Users\Administrator\Desktop\updated-main-config.js" -ForegroundColor Yellow
Write-Host ""
Write-Host "🎯 NEXT STEPS:" -ForegroundColor Cyan
Write-Host "1. Copy this configuration into your main.js file" -ForegroundColor White
Write-Host "2. Test each layer URL in browser first" -ForegroundColor White
Write-Host "3. Update your web application layer controls" -ForegroundColor White
Write-Host ""
Write-Host "🔗 TEST THESE URLS:" -ForegroundColor Yellow
Write-Host "Flood Zones: http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Merged_FloodZones_AB&outputFormat=json" -ForegroundColor Green
Write-Host "Population: http://34.245.84.2:8080/geoserver/Floods/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Floods:Pop_density_Wicklow&outputFormat=json" -ForegroundColor Green
Write-Host "Rivers: http://34.245.84.2:8080/geoserver/Wicklow/wfs?service=WFS&version=1.1.0&request=GetFeature&typeName=Wicklow:rivers&outputFormat=json" -ForegroundColor Green
