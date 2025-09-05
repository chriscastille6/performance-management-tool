# Package Installation Script for HRIS Analytics Suite
# This script installs all required packages for the integrated application

# List of required packages
required_packages <- c(
  # Core Shiny packages
  "shiny",
  "shinydashboard",
  "shinyWidgets",
  
  # Data manipulation and analysis
  "dplyr",
  "tidyr",
  "readxl",
  "writexl",
  
  # Visualization
  "plotly",
  "networkD3",
  
  # Data tables and display
  "DT",
  
  # Additional utilities
  "jsonlite",
  "stringr",
  
  # PDF generation
  "rmarkdown",
  "knitr",
  "pandoc",
  
  # Excel file handling
  "openxlsx",
  
  # Network visualization
  "igraph",
  
  # Additional utilities
  "scales",
  "lubridate"
)

# Function to install packages if not already installed
install_if_missing <- function(packages) {
  for (package in packages) {
    if (!require(package, character.only = TRUE, quietly = TRUE)) {
      cat("Installing", package, "...\n")
      install.packages(package, dependencies = TRUE)
      cat(package, "installed successfully!\n")
    } else {
      cat(package, "is already installed.\n")
    }
  }
}

# Function to check package versions
check_package_versions <- function(packages) {
  cat("\nPackage Versions:\n")
  cat("================\n")
  for (package in packages) {
    if (require(package, character.only = TRUE, quietly = TRUE)) {
      version <- packageVersion(package)
      cat(sprintf("%-15s %s\n", package, version))
    } else {
      cat(sprintf("%-15s NOT INSTALLED\n", package))
    }
  }
}

# Main installation process
cat("HRIS Analytics Suite - Package Installation\n")
cat("==========================================\n\n")

# Install packages
cat("Installing required packages...\n")
install_if_missing(required_packages)

# Check versions
check_package_versions(required_packages)

# Test if all packages can be loaded
cat("\nTesting package loading...\n")
cat("========================\n")

load_errors <- c()
for (package in required_packages) {
  tryCatch({
    library(package, character.only = TRUE)
    cat(sprintf("%-15s ✓ Loaded successfully\n", package))
  }, error = function(e) {
    load_errors <<- c(load_errors, package)
    cat(sprintf("%-15s ✗ Failed to load: %s\n", package, e$message))
  })
}

if (length(load_errors) == 0) {
  cat("\n✓ All packages installed and loaded successfully!\n")
  cat("You can now run the HRIS Analytics Suite application.\n")
} else {
  cat("\n✗ Some packages failed to load:\n")
  for (pkg in load_errors) {
    cat("  -", pkg, "\n")
  }
  cat("\nPlease try reinstalling the failed packages manually.\n")
}

# Additional setup instructions
cat("\nSetup Instructions:\n")
cat("==================\n")
cat("1. Run this script to install all required packages\n")
cat("2. Launch the application using: shiny::runApp()\n")
cat("3. Or use the integrated app: source('app_integrated.R')\n")
cat("4. For development, use the modular app: source('app.R')\n")

cat("\nInstallation complete!\n") 