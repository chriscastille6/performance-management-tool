# 🏢 HRIS Web Applications Suite

A comprehensive collection of web applications for Human Resource Information Systems (HRIS) education and analytics, developed with AI assistance for enhanced learning experiences.

[![R](https://img.shields.io/badge/R-4.0+-blue.svg)](https://www.r-project.org/)
[![Shiny](https://img.shields.io/badge/Shiny-Framework-brightgreen.svg)](https://shiny.rstudio.com/)
[![AI-Assisted](https://img.shields.io/badge/AI-Assisted-purple.svg)](https://claude.ai/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🎯 Project Overview

This repository contains modern web applications designed to enhance Human Resources education through interactive simulations, analytics tools, and experiential learning platforms. Each application combines pedagogical best practices with cutting-edge technology to provide students with practical, real-world HR experience.

## 📦 Applications Included

### 🎭 Performance Management Role-Play Tool
**Location**: `interpretive-sim-augmentations/`

An advanced educational application for experiential learning in performance management skills.

**Features:**
- Interactive 9-box performance matrix with employee segmentation
- Random role assignment with authentic employee profiles  
- Method-specific performance data generation (MBO, Critical Incident, BARS, Psychological)
- Dual PDF system with supervisor and employee materials
- Real-time assessment and feedback frameworks
- Comprehensive learning documentation and reporting

**🚀 [Live Demo](https://your-account.shinyapps.io/performance-management-tool)** | **📚 [Documentation](interpretive-sim-augmentations/README_PERFORMANCE_MANAGEMENT.md)**

### 📊 HR Analytics Suite
**Location**: `features/HR Analytics ShinyApp/`

Comprehensive analytics tools for HR data analysis and visualization.

**Features:**
- Human Capital ROI Analysis
- Interactive HRIS Experience
- Modern Budgeting & Financial Tools
- Turnover Analysis and Forecasting
- Employee Performance Analytics

### 📈 Additional Tools
- **Absenteeism Analysis**: `features/absenteeism/`
- **Compensation Analytics**: Data-driven compensation analysis tools
- **Training ROI**: Training effectiveness measurement tools

## 🤖 AI-Assisted Development

This project showcases the potential of human-AI collaboration in educational technology development. All applications were developed with significant assistance from **Claude AI (Anthropic)**, contributing to:

- **Application Architecture**: Modern, scalable design patterns
- **Educational Framework**: Evidence-based learning methodologies  
- **User Experience**: Intuitive interfaces and workflows
- **Content Development**: Authentic HR scenarios and assessments
- **Technical Implementation**: Advanced features and optimizations

The collaboration demonstrates how AI can accelerate educational technology development while maintaining pedagogical rigor and professional standards.

## 🚀 Quick Start

### Prerequisites
```r
# Install R (4.0 or higher)
# Install required packages
install.packages(c("shiny", "shinydashboard", "plotly", "dplyr", "DT", "rmarkdown"))
```

### Clone and Run
```bash
# Clone the repository
git clone https://github.com/ccastille/Web-apps-for-HRIS.git

# Navigate to specific application
cd "Web apps for HRIS/interpretive-sim-augmentations"

# Run the Performance Management Tool
Rscript run_performance_app.R

# Access at http://localhost:3838
```

### Deploy to ShinyApps.io
```r
# Configure your account (one time)
rsconnect::setAccountInfo(name='your-account', token='your-token', secret='your-secret')

# Deploy
source("deploy_to_shinyapps.R")
```

## 📚 Educational Applications

### 🎓 For Instructors
- **Experiential Learning**: Hands-on skill development through realistic simulations
- **Assessment Integration**: Built-in evaluation frameworks and documentation
- **Scalable Deployment**: Cloud-based access for entire classes
- **Customizable Content**: Adaptable scenarios and assessment criteria

### 👨‍🎓 For Students  
- **Practical Skills**: Real-world HR competency development
- **Multiple Perspectives**: Experience different organizational roles
- **Professional Documentation**: Portfolio-quality learning artifacts
- **Immediate Feedback**: Real-time assessment and guidance

### 🏢 For Professionals
- **Skill Refresher**: Update performance management capabilities
- **Training Tool**: Onboard new managers with simulation experience
- **Assessment Platform**: Evaluate management readiness
- **Professional Development**: Continuous learning and improvement

## 🛠️ Technical Architecture

### Built With
- **R Shiny**: Interactive web application framework
- **shinydashboard**: Professional dashboard layouts
- **plotly**: Dynamic, interactive visualizations
- **DT**: Advanced data table functionality
- **rmarkdown**: Professional report generation
- **Modern CSS/HTML**: Responsive, mobile-friendly interfaces

### Key Design Principles
- **Modular Architecture**: Reusable, maintainable components
- **Responsive Design**: Works across devices and screen sizes
- **Professional UX**: Industry-standard interface patterns
- **Educational Focus**: Learning-centered design decisions
- **Scalable Deployment**: Cloud-ready for institutional use

## 📈 Impact & Usage

### Educational Institutions
- **Nicholls State University**: Primary development and testing environment
- **Management Education**: Performance management, HR analytics courses
- **Student Portfolios**: Professional documentation for career development

### Research Applications
- **Educational Technology**: Human-AI collaboration case studies
- **Learning Analytics**: Effectiveness measurement and optimization
- **HR Education**: Best practices in experiential learning design

## 🤝 Contributing

We welcome contributions from educators, developers, and HR professionals!

### How to Contribute
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Maintain educational focus in all features
- Include comprehensive documentation
- Follow R/Shiny best practices
- Test thoroughly before submitting
- Acknowledge AI assistance where applicable

## 📄 License & Attribution

### License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### Citation
```
Castille, C. M. (2024). HRIS Web Applications Suite: AI-Assisted Educational Tools for Human Resource Management. Nicholls State University. Available at: https://github.com/ccastille/Web-apps-for-HRIS
```

### AI Assistance Acknowledgment
All applications in this suite were developed with significant assistance from Claude AI (Anthropic). This collaboration demonstrates the potential for human-AI partnerships in educational technology development. Please maintain this acknowledgment in any derivative works.

## 👨‍🎓 Author & Contact

**Dr. Christopher Castille**  
Professor of Management  
Nicholls State University  
📧 christopher.castille@nicholls.edu  
🔗 [LinkedIn](https://linkedin.com/in/christopher-castille)  
🌐 [Academic Profile](https://www.nicholls.edu/directory/christopher-castille/)

## 🔗 Resources & Links

- **🚀 Live Applications**: [ShinyApps.io Portfolio](https://christopher-m-castille.shinyapps.io/)
- **📚 Documentation**: [GitHub Pages](https://ccastille.github.io/Web-apps-for-HRIS/)
- **🐛 Issues & Support**: [GitHub Issues](https://github.com/ccastille/Web-apps-for-HRIS/issues)
- **💬 Discussions**: [GitHub Discussions](https://github.com/ccastille/Web-apps-for-HRIS/discussions)
- **📧 Contact**: christopher.castille@nicholls.edu

## 🎯 Future Development

### Planned Features
- **Multi-language Support**: International accessibility
- **Advanced Analytics**: Machine learning integration
- **Mobile Optimization**: Enhanced mobile experience
- **LMS Integration**: Learning Management System connectivity
- **Assessment Analytics**: Detailed learning outcome tracking

### Community Requests
- Additional HR simulation scenarios
- Enhanced reporting capabilities  
- Integration with existing HR systems
- Instructor dashboard and analytics
- Student progress tracking

---

**Version 1.0** | **Built with R Shiny & Claude AI** | **December 2024**

*This project demonstrates the future of educational technology through human-AI collaboration, creating tools that enhance learning while maintaining pedagogical excellence.*