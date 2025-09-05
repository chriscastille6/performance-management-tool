# HR Budget Analysis Tool - Shiny Version

A comprehensive R Shiny web application for analyzing HR budget data, specifically designed for the HRManagement Interpretive Simulation. This tool provides interactive visualizations and analysis capabilities for HR budget planning and decision-making.

## Features

### 📊 Interactive Dashboard
- **Overview Metrics**: Total employees, salary costs, training budgets
- **Department Distribution**: Visual breakdown of workforce by department
- **Salary Analysis**: Distribution and trends in compensation

### 📈 Analysis Modules
- **Staffing Analysis**: Employee distribution, diversity targets, transition matrices
- **Compensation Analysis**: Salary statistics, department comparisons, range analysis
- **Training Analysis**: Budget allocation, per-employee costs, category breakdown
- **Administrative Costs**: Cost tracking, percentage analysis, trends

### 🔧 Technical Features
- **Excel File Upload**: Direct import of HR data files
- **Interactive Visualizations**: Plotly charts with zoom, pan, and hover capabilities
- **Responsive Design**: Works on desktop and mobile devices
- **Real-time Analysis**: Instant calculations and updates

## New Features (2024)

- **Workforce Planning**: Visualize and plan employee flows with a transition matrix heatmap, scenario selector, and ROI projections. Build workforce plans that account for overtime and deliver positive ROI.
- **HR Budgeting**: Explore a Sankey diagram showing HR budget allocation from broad to narrow categories, using real sample Excel data.
- **Human Capital ROI Calculator**: Input key variables and instantly see ROI calculations and visualizations.
- **Sample Data Integration**: The app can load and merge all Excel files from the `sample reports` folder for instant demo and exploration.

## Installation

### Prerequisites
- R (version 4.0 or higher)
- RStudio (recommended for development)

### Setup Instructions

1. **Clone or download this repository**

2. **Install required R packages**:
   ```r
   # Run the installation script
   source("install_packages.R")
   
   # Or install manually:
   install.packages(c("shiny", "shinydashboard", "plotly", "readxl", 
                     "dplyr", "tidyr", "DT", "shinyWidgets"))
   ```

3. **Launch the application**:
   ```r
   # Method 1: Using R console
   shiny::runApp()
   
   # Method 2: Using RStudio
   # Open app.R and click "Run App"
   ```

## Data Format

Your Excel file should contain the following columns:

| Column | Description | Required |
|--------|-------------|----------|
| `employee_id` | Unique identifier for each employee | Yes |
| `department` | Department name | Yes |
| `salary` | Annual salary amount | Yes |
| `training_budget` | Allocated training budget | Optional |
| `admin_costs` | Administrative costs | Optional |

### Sample Data Structure
```csv
employee_id,department,salary,training_budget,admin_costs
E001,Engineering,75000,5000,2500
E002,Marketing,65000,3000,2000
E003,HR,60000,4000,1500
```

## Usage

1. **Upload Data**: Use the "Data Upload" tab to select and upload your Excel file
2. **Analyze**: Click "Analyze Data" to process your file
3. **Explore**: Navigate through the different analysis tabs to view insights
4. **Interact**: Use the interactive charts to explore your data in detail

## Analysis Capabilities

### Staffing Analysis
- Employee count by department
- Diversity targets (women, racially minoritized groups)
- Transition probability matrices for career progression

### Compensation Analysis
- Average, median, and range statistics
- Department-wise salary comparisons
- Salary distribution histograms

### Training Analysis
- Total and per-employee training budgets
- Training budget vs salary correlations
- Category-wise budget breakdown

### Administrative Costs
- Total administrative costs
- Cost per employee metrics
- Percentage of total budget

## Customization

### Adding New Visualizations
The app is modular and easy to extend. To add new charts:

1. Add new `plotlyOutput()` in the UI
2. Create corresponding `renderPlotly()` in the server
3. Update the `analyze_data()` function if needed

### Modifying Analysis Logic
The `analyze_data()` function contains all the analysis logic and can be customized for specific business needs.

## Troubleshooting

### Common Issues

1. **Package Installation Errors**:
   ```r
   # Try installing from CRAN with specific repository
   install.packages("package_name", repos = "https://cran.rstudio.com/")
   ```

2. **Excel File Reading Issues**:
   - Ensure file is in .xlsx or .xls format
   - Check that column names match expected format
   - Verify file is not corrupted

3. **Memory Issues**:
   - For large datasets, consider data sampling
   - Increase R memory limit if needed

## Dependencies

- **shiny**: Web application framework
- **shinydashboard**: Dashboard layout components
- **plotly**: Interactive visualizations
- **readxl**: Excel file reading
- **dplyr**: Data manipulation
- **tidyr**: Data tidying
- **DT**: Interactive data tables
- **shinyWidgets**: Enhanced UI widgets

## License

MIT License

## Support

For issues or questions, please refer to the original Flask version documentation or create an issue in the repository. 