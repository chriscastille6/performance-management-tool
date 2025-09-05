# HRIS Analytics Suite - Quick Start Script
# This script provides a simple way to get the application running

cat("HRIS Analytics Suite - Quick Start\n")
cat("================================\n\n")

# Check if required packages are installed
required_packages <- c("shiny", "shinydashboard", "plotly", "dplyr", "DT", "shinyWidgets", "networkD3")

missing_packages <- c()
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    missing_packages <- c(missing_packages, pkg)
  }
}

if (length(missing_packages) > 0) {
  cat("Installing missing packages...\n")
  source("install_packages.R")
} else {
  cat("✓ All required packages are installed!\n")
}

# Check if modules exist
module_files <- c(
  "modules/hc_roi/hc_roi_module.R",
  "modules/hris_simulator/hris_simulator_module.R", 
  "modules/budget_analysis/budget_analysis_module.R",
  "modules/financial_statements/financial_statements_module.R",
  "utils/common_functions.R"
)

missing_modules <- c()
for (file in module_files) {
  if (!file.exists(file)) {
    missing_modules <- c(missing_modules, file)
  }
}

if (length(missing_modules) > 0) {
  cat("\n⚠️  Warning: Some module files are missing:\n")
  for (file in missing_modules) {
    cat("  -", file, "\n")
  }
  cat("\nPlease ensure all files are present before running the application.\n")
} else {
  cat("✓ All module files are present!\n")
}

# Launch options
cat("\nLaunch Options:\n")
cat("===============\n")
cat("1. Integrated Application (Recommended):\n")
cat("   source('app_integrated.R')\n\n")
cat("2. Original Application:\n")
cat("   shiny::runApp()\n\n")
cat("3. Manual launch:\n")
cat("   library(shiny)\n")
cat("   runApp()\n\n")

# Ask user preference
cat("Which option would you like to use? (1-3): ")
user_choice <- readline()

if (user_choice == "1") {
  cat("\nLaunching integrated application...\n")
  source("app_integrated.R")
} else if (user_choice == "2") {
  cat("\nLaunching original application...\n")
  shiny::runApp()
} else if (user_choice == "3") {
  cat("\nManual launch selected. Use the commands above to start the application.\n")
} else {
  cat("\nInvalid choice. Please run the script again and select 1, 2, or 3.\n")
}

cat("\nQuick Start complete!\n")
cat("For more information, see the USER_GUIDE.md file.\n") 