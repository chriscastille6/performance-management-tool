# 🎯 Performance Management Role-Play Tool

An AI-assisted educational application for experiential learning in performance management skills, developed using R Shiny with Claude AI collaboration.

## 🎓 Educational Overview

This interactive tool provides students with hands-on experience in conducting performance reviews through realistic role-play scenarios. Students learn from both supervisor and employee perspectives using authentic appraisal methods and assessment frameworks.

### 🎯 Key Learning Outcomes

- **Performance Review Skills**: Practice delivering constructive feedback using professional appraisal methods
- **Feedback Assessment**: Learn to evaluate feedback quality using evidence-based criteria  
- **Multiple Perspectives**: Experience both supervisor and employee roles through role reversal
- **Method Application**: Apply different appraisal approaches (MBO, Critical Incident, BARS, Psychological)
- **Professional Development**: Develop workplace-ready performance management skills

## 🚀 Features

### 📊 Interactive 9-Box Performance Matrix
- Visual employee performance and potential assessment
- Employee segmentation by supervisory levels (2-5)
- Real-time data visualization with employee positioning

### 🎭 Authentic Role-Play System
- Random role assignment with realistic employee profiles
- Method-specific performance data generation
- Structured assessment frameworks for feedback quality

### 📋 Dual PDF Documentation System
- **Supervisor Reports**: Coaching guidance and performance data
- **Employee Reports**: Assessment criteria and feedback observation tools
- **Confidential Design**: Maintains authenticity by preventing supervisors from seeing assessment criteria

### 📈 Comprehensive Assessment Framework
- Real-time feedback quality evaluation
- Professional development documentation
- Learning outcome capture and reporting

## 🔧 Technical Architecture

### Built With
- **R Shiny**: Web application framework
- **shinydashboard**: UI components and layout
- **plotly**: Interactive visualizations
- **DT**: Data table interfaces
- **rmarkdown**: PDF report generation
- **dplyr**: Data manipulation

### Module Structure
```
interpretive-sim-augmentations/
├── modules/
│   └── performance_management/
│       └── performance_management_module.R
├── www/
│   └── HCROI.png
├── run_performance_app.R
├── deploy_to_shinyapps.R
└── docs/
```

## 🏃‍♂️ Quick Start

### Local Development
```r
# Clone the repository
git clone https://github.com/ccastille/Web-apps-for-HRIS.git

# Navigate to the performance management tool
cd "Web apps for HRIS/interpretive-sim-augmentations"

# Install required packages
install.packages(c("shiny", "shinydashboard", "plotly", "dplyr", "DT", "rmarkdown"))

# Run the application
Rscript run_performance_app.R

# Access at http://localhost:3838
```

### ShinyApps.io Deployment
```r
# Configure your ShinyApps.io account (one time setup)
rsconnect::setAccountInfo(name='your-account', token='your-token', secret='your-secret')

# Deploy the application
source("deploy_to_shinyapps.R")
```

## 📚 Usage Guide

### Step-by-Step Workflow

1. **Step 1: Appraisal System Setup**
   - Select appraiser type (Supervisor, Supervisor & subordinates, etc.)
   - Choose appraisal method (MBO, Critical Incident, BARS, Psychological)

2. **Step 2: 9-Box Performance Matrix**
   - Review employee distribution across performance/potential dimensions
   - Segment by all employees vs. supervisory levels

3. **Step 3: Random Role Assignment**
   - Enter student names for role-play partners
   - Receive random supervisor/employee assignments
   - View assigned employee profiles

4. **Step 4: Development Guidance**
   - Download role-specific preparation materials
   - **Critical**: Supervisor downloads employee report without reading it
   - Access coaching guidance and assessment criteria

5. **Step 5: Structured Role-Play Execution & Assessment**
   - Conduct performance review using provided materials
   - Complete real-time assessment of feedback quality
   - Document learning outcomes and insights
   - Switch roles for complete perspective learning

### Assessment Features

#### For Supervisors:
- Performance review execution checklist
- Specific talking points based on employee 9-box position
- Structured discussion flow and timing guidance

#### For Employees:
- 5-point feedback quality scorecard
- Behavioral observation criteria
- Active participation checklist

## 🤖 AI-Assisted Development

This application was developed through collaboration between human expertise in HR education and Claude AI (Anthropic). The AI contributed significantly to:

- **Application Architecture**: Shiny module design and structure
- **Educational Framework**: Assessment criteria and learning objectives
- **User Experience**: Interface design and workflow optimization
- **Content Development**: Performance management methods and data generation
- **Technical Implementation**: PDF generation, data handling, and deployment

The collaboration resulted in a comprehensive learning tool that combines pedagogical best practices with modern web application capabilities.

## 📈 Educational Impact

### Authentic Learning Experience
- **Realistic Scenarios**: Based on actual performance management practices
- **Professional Standards**: Industry-appropriate assessment criteria
- **Skills Transfer**: Direct application to workplace situations

### Assessment Integration
- **Portfolio Development**: Professional documentation for career use
- **Instructor Support**: Comprehensive reporting for evaluation
- **Self-Reflection**: Structured learning outcome capture

## 🛠️ Development & Contribution

### Local Development Setup
```r
# Install development dependencies
install.packages(c("devtools", "testthat", "roxygen2"))

# Run tests (if available)
testthat::test_dir("tests/")

# Check code quality
lintr::lint_package()
```

### Contributing
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License & Citation

### License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### Citation
```
Castille, C. M. (2024). Performance Management Role-Play Tool: An AI-Assisted Educational Application for Experiential Learning in Performance Management. Nicholls State University. Available at: https://github.com/ccastille/Web-apps-for-HRIS
```

### AI Assistance Acknowledgment
This work was developed with significant assistance from Claude AI (Anthropic). Please maintain this acknowledgment in any derivative works.

## 👨‍🎓 Author & Contact

**Dr. Christopher Castille**  
Professor of Management  
Nicholls State University  
📧 christopher.castille@nicholls.edu

## 🔗 Links

- **Live Application**: [ShinyApps.io Deployment](https://your-account.shinyapps.io/performance-management-tool)
- **Documentation**: [GitHub Pages](https://github.com/ccastille/Web-apps-for-HRIS/tree/main/interpretive-sim-augmentations/docs)
- **Source Code**: [GitHub Repository](https://github.com/ccastille/Web-apps-for-HRIS)
- **Issues & Support**: [GitHub Issues](https://github.com/ccastille/Web-apps-for-HRIS/issues)

---

**Version 1.0** | Built with R Shiny & Claude AI | December 2024
