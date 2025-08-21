# Flood Risk and Population Exposure in Ireland
## Interactive Web Atlas

A comprehensive GIS web mapping project analyzing flood risk patterns and population exposure across Ireland using modern web technologies and open data sources.

![Project Status](https://img.shields.io/badge/Status-Active%20Development-green)
![License](https://img.shields.io/badge/License-MIT-blue)
![Academic Project](https://img.shields.io/badge/Type-Academic%20Research-orange)

## 🌊 Project Overview

This project creates an interactive web atlas that visualizes the relationship between flood hazard zones and population density across Ireland. It serves as both an academic research tool and a public information resource for understanding flood risk exposure patterns.

### Key Features
- **Interactive Mapping**: Leaflet.js-powered maps with layer controls
- **Dual Data Integration**: WMS flood zones and WFS population data
- **Responsive Design**: Mobile-friendly interface with accessibility features
- **Academic Rigor**: Comprehensive documentation and methodology
- **Performance Optimized**: AWS cloud infrastructure with CDN delivery

## 🚀 Quick Start

### Prerequisites
- Modern web browser with JavaScript enabled
- Internet connection for map tiles and data services
- (Optional) Local web server for development

### Running the Application
1. **Clone or Download** this repository
2. **Open** `index.html` in a web browser
3. **Explore** the interactive map and content sections

For development:
```bash
# Using Python's built-in server
python -m http.server 8000

# Using Node.js http-server
npx http-server -p 8000

# Then visit http://localhost:8000
```

## 📋 Assignment Requirements

This project fulfills academic requirements across four key areas:

### Part 1: Web Map Creation (30 marks)
✅ **Interactive web map with two data layers**
- Flood hazard zones (WMS from GeoServer)
- Population density polygons (WFS from GeoServer)
- Data stored in PostGIS database
- Multiple basemap options (OSM, Satellite, Terrain, Dark)
- Proper symbology and classification
- Legend, scale bar, and attribution

✅ **Technical Standards**
- Clean separation: HTML structure, CSS styling, JavaScript functionality
- No Qgis2web plugin used
- Performance considerations for complex data
- Responsive design for multiple devices

### Part 2: Webpage Integration (30 marks)
✅ **Comprehensive content sections**
- Project overview and objectives
- Detailed methodology explanation
- Spatial analysis results
- Data sources and attribution
- Academic writing standards

✅ **Multimedia Integration**
- Structured layout with navigation
- Placeholder areas for graphics and videos
- Professional typography and design
- Accessible color schemes and contrasts

### Part 3: Web Atlas Development (30 marks)
🔄 **Multiple map views** (In Development)
- Additional analysis maps
- Different scale presentations
- Varied basemap integrations
- Advanced spatial analysis results

### Part 4: Documentation (30 marks)
✅ **Academic documentation**
- Technology stack explanation
- Data model and processing methodology
- Development challenges and solutions
- Comprehensive references and citations

## 🛠️ Technology Stack

### Frontend
- **HTML5**: Semantic markup with accessibility features
- **CSS3**: Responsive design with Grid/Flexbox layouts
- **JavaScript (ES6+)**: Modular architecture with error handling
- **Leaflet.js 1.9.4**: Interactive mapping library

### Backend & Data
- **PostGIS**: Spatial database on AWS RDS
- **GeoServer**: OGC web services (WMS/WFS) on AWS EC2
- **OGC Standards**: WMS for styled maps, WFS for vector data

### Infrastructure
- **AWS S3**: Static website hosting
- **AWS CloudFront**: Global CDN for performance
- **AWS EC2**: GeoServer application hosting
- **AWS RDS**: Managed PostgreSQL with PostGIS

## 📊 Data Sources

### Primary Datasets
- **Flood Risk Data**: Office of Public Works (OPW) Ireland
- **Population Statistics**: Central Statistics Office (CSO) Census 2022
- **Administrative Boundaries**: Ordnance Survey Ireland (OSI)
- **Additional Sources**: Environmental Protection Agency (EPA)

### Data Processing
- **Coordinate System**: Irish Transverse Mercator (ITM - EPSG:2157)
- **Quality Control**: Geometric validation and attribute standardization
- **Performance Optimization**: Scale-dependent generalization
- **Attribution**: Comprehensive source citations and licensing

## 🏗️ Project Structure

```
flood-risk-ireland/
├── 📄 index.html              # Main webpage structure
├── 🎨 styles.css              # Complete styling and responsive design
├── ⚡ main.js                 # Leaflet mapping and interactions
├── 📚 documentation/          # Academic reports and methodology
│   └── academic-report.md     # Comprehensive project documentation
├── 📁 assets/                 # Images, icons, and media files
├── 💾 data/                   # Sample datasets and schemas
├── ⚙️ .github/                # Development configuration
│   └── copilot-instructions.md
└── 📖 README.md               # This file
```

## 🌐 Configuration

### AWS GeoServer Setup
Update the configuration in `main.js`:

```javascript
const CONFIG = {
    GEOSERVER: {
        BASE_URL: 'https://your-ec2-instance.amazonaws.com:8080/geoserver',
        WORKSPACE: 'flood_risk_ireland',
        WMS: {
            FLOOD_ZONES: 'flood_risk_ireland:flood_hazard_zones',
            POPULATION: 'flood_risk_ireland:population_density'
        },
        WFS: {
            POPULATION: 'flood_risk_ireland:population_density_polygons'
        }
    }
};
```

### Local Development
For development without AWS infrastructure, the application includes fallback sample data that demonstrates all functionality.

## 🎯 Key Features

### Interactive Mapping
- **Layer Controls**: Toggle flood zones and population data
- **Basemap Selection**: Multiple tile layer options
- **Responsive Popups**: Detailed feature information
- **Mobile Optimization**: Touch-friendly controls

### Spatial Analysis
- **Risk Assessment**: Population exposure to flood hazards
- **Statistical Summaries**: County and regional comparisons
- **Visual Classification**: Color-coded risk levels
- **Temporal Patterns**: Historical and projected trends

### Academic Integration
- **Methodology Documentation**: Detailed technical explanations
- **Source Attribution**: Comprehensive data citations
- **Reproducible Research**: Clear processing workflows
- **Standards Compliance**: OGC and academic standards

## 📱 Browser Support

- **Desktop**: Chrome 90+, Firefox 88+, Safari 14+, Edge 90+
- **Mobile**: iOS Safari 14+, Chrome Mobile 90+, Samsung Internet 13+
- **Accessibility**: Screen readers, keyboard navigation, high contrast

## 🔧 Development

### Code Standards
- **Modular Architecture**: Clear separation of concerns
- **Error Handling**: Graceful degradation and user feedback
- **Performance**: Optimized data loading and rendering
- **Documentation**: Comprehensive code comments

### Testing
- **Cross-browser**: Desktop and mobile compatibility
- **Accessibility**: WCAG 2.1 AA compliance
- **Performance**: Page load and interaction optimization
- **Data Integration**: WMS/WFS service connectivity

## 📈 Performance Optimization

### Data Management
- **Spatial Indexing**: GIST indexes for geometric queries
- **Generalization**: Scale-dependent geometry simplification
- **Caching**: Browser and server-side caching strategies
- **Compression**: GZip compression for all assets

### Frontend Optimization
- **Lazy Loading**: On-demand data fetching
- **Responsive Images**: Multiple resolution support
- **Minification**: Compressed CSS and JavaScript
- **CDN Delivery**: Global content distribution

## 🤝 Contributing

This is an academic project, but suggestions and improvements are welcome:

1. **Fork** the repository
2. **Create** a feature branch
3. **Commit** your changes with clear messages
4. **Push** to your branch
5. **Create** a Pull Request

### Areas for Enhancement
- Additional basemap providers
- Advanced spatial analysis tools
- Real-time data integration
- Mobile application development

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### Data Licensing
- **OPW Flood Data**: Open Government License
- **CSO Population Data**: Open Data License
- **OSI Boundaries**: Public Sector Information License
- **Base Maps**: Various (see attribution in application)

## 🙏 Acknowledgments

- **Office of Public Works (OPW)** for flood hazard mapping data
- **Central Statistics Office (CSO)** for population statistics
- **Ordnance Survey Ireland (OSI)** for administrative boundaries
- **Environmental Protection Agency (EPA)** for additional datasets
- **Leaflet.js Community** for excellent mapping library
- **PostGIS/GeoServer Communities** for robust spatial infrastructure

## 📞 Contact

**Academic Project Information**
- **Student**: [Your Name]
- **Institution**: [Your Institution]
- **Course**: [Course Code and Name]
- **Supervisor**: [Supervisor Name]
- **Year**: 2025

## 🔗 Links

- **Live Demo**: [Your deployment URL]
- **Documentation**: [./documentation/academic-report.md](./documentation/academic-report.md)
- **Data Sources**: 
  - [OPW Flood Info](http://www.floodinfo.ie)
  - [CSO Ireland](https://www.cso.ie)
  - [Data.gov.ie](https://data.gov.ie)

---

**Last Updated**: March 2025 | **Version**: 1.0 | **Status**: Active Development
