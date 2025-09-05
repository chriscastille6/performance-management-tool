# Test script for HR Budget Shiny App
cat("Testing HR Budget Shiny App...\n")

# Load required packages
tryCatch({
  library(shiny)
  library(shinydashboard)
  library(plotly)
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(DT)
  library(shinyWidgets)
  cat("✓ All packages loaded successfully\n")
}, error = function(e) {
  cat("✗ Error loading packages:", e$message, "\n")
  stop("Package loading failed")
})

# Test if app.R can be sourced
tryCatch({
  source("app.R")
  cat("✓ app.R sourced successfully\n")
}, error = function(e) {
  cat("✗ Error sourcing app.R:", e$message, "\n")
  stop("App sourcing failed")
})

# Test if we can create the app object
tryCatch({
  app <- shinyApp(ui = ui, server = server)
  cat("✓ Shiny app object created successfully\n")
}, error = function(e) {
  cat("✗ Error creating app object:", e$message, "\n")
  stop("App object creation failed")
})

cat("✓ All tests passed! The app should work correctly.\n")
cat("To run the app, use: R --slave -e 'shiny::runApp(port = 3838, launch.browser = FALSE)'\n") 