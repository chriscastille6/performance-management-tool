#!/usr/bin/env Rscript

# HR Budget Analysis Shiny App Launcher
cat("🚀 Launching HR Budget Analysis Shiny App...\n")

# Set working directory to script location
setwd(dirname(parent.frame(2)$ofile))

# Load required packages
cat("📦 Loading packages...\n")
library(shiny)
library(shinydashboard)
library(plotly)
library(readxl)
library(dplyr)
library(tidyr)
library(DT)
library(shinyWidgets)

# Source the app
cat("📄 Loading app...\n")
source("app.R")

# Create the app object
cat("🔧 Creating app object...\n")
app <- shinyApp(ui = ui, server = server)

# Launch the app
cat("🌐 Starting server on port 3838...\n")
cat("📱 Open your browser and go to: http://localhost:3838\n")
cat("⏹️  Press Ctrl+C to stop the server\n\n")

# Run the app
runApp(app, port = 3838, launch.browser = FALSE, host = "127.0.0.1") 