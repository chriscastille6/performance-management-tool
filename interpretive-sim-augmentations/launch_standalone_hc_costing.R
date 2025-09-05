# Launch script for Standalone Human Capital Costing App
# This app focuses specifically on HCROI, turnover costing, and absenteeism costing

# Load required libraries
library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)
library(shinyWidgets)

# Check if required packages are installed
required_packages <- c("shiny", "shinydashboard", "plotly", "dplyr", "DT", "shinyWidgets")
missing_packages <- required_packages[!required_packages %in% installed.packages()[,"Package"]]

if (length(missing_packages) > 0) {
  cat("Installing missing packages:", paste(missing_packages, collapse = ", "), "\n")
  install.packages(missing_packages)
}

# Launch the standalone app
cat("Launching Standalone Human Capital Costing App...\n")
cat("This app includes:\n")
cat("- Turnover Costing Calculator\n")
cat("- Absenteeism Costing Calculator (12-step methodology)\n")
cat("- Human Capital ROI Calculator (Fitz-Enz methodology)\n")
cat("- Results Summary with integrated cost analysis\n\n")

# Run the app
shiny::runApp("standalone_hc_costing_app.R", port = 3838)
