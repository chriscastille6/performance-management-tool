#!/usr/bin/env Rscript

cat("=== HR Budget Analysis Shiny App ===\n")
cat("Starting app...\n")

# Load packages
library(shiny)
library(shinydashboard)
library(plotly)
library(readxl)
library(dplyr)
library(tidyr)
library(DT)
library(shinyWidgets)

cat("Packages loaded successfully\n")

# Source the app
source("app.R")
cat("App sourced successfully\n")

# Create app object
app <- shinyApp(ui = ui, server = server)
cat("App object created successfully\n")

cat("Starting server on http://localhost:3838\n")
cat("Press Ctrl+C to stop\n\n")

# Run the app
tryCatch({
  runApp(app, port = 3838, launch.browser = FALSE, host = "127.0.0.1")
}, error = function(e) {
  cat("Error running app:", e$message, "\n")
}, warning = function(w) {
  cat("Warning:", w$message, "\n")
}) 