#!/usr/bin/env Rscript

# HR Budget Analysis Tool - Shiny App Launcher
# This script installs required packages and launches the Shiny application

cat("🚀 Starting HR Budget Analysis Tool (Shiny Version)...\n\n")

# Required packages
required_packages <- c(
  "shiny",
  "shinydashboard", 
  "plotly",
  "readxl",
  "dplyr",
  "tidyr",
  "DT",
  "shinyWidgets"
)

# Function to install packages if not available
install_if_missing <- function(package) {
  if (!require(package, character.only = TRUE, quietly = TRUE)) {
    cat(paste("📦 Installing", package, "...\n"))
    install.packages(package, repos = "https://cran.rstudio.com/")
    library(package, character.only = TRUE)
    cat(paste("✅", package, "installed and loaded\n"))
  } else {
    cat(paste("✅", package, "already available\n"))
  }
}

# Install and load all required packages
cat("📋 Checking and installing required packages...\n")
for (package in required_packages) {
  install_if_missing(package)
}

cat("\n🎯 All packages ready! Launching Shiny app...\n")
cat("📱 The app will open in your default web browser\n")
cat("🛑 Press Ctrl+C to stop the application\n\n")

# Launch the Shiny app
shiny::runApp(port = 3838, launch.browser = TRUE) 