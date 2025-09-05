# Launch script for HRIS Simulator App with Demographics
# This app includes the enhanced HRIS simulator with demographics tab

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

# Launch the HRIS simulator app
cat("Launching HRIS Simulator App with Demographics...\n")
cat("This app includes:\n")
cat("- Employee Overview Dashboard\n")
cat("- Turnover Analysis\n")
cat("- Performance Metrics\n")
cat("- Demographics Analysis (NEW!)\n")
cat("  - Absolute numbers and percentages\n")
cat("  - Box plots without whiskers\n")
cat("  - Gender, age, education, ethnicity breakdowns\n")
cat("- Employee Details\n\n")

# Run the app
shiny::runApp("app.R", port = 3839)
