# Simple Performance Management App - Robust Launch
# This version ensures the app stays running

# Load required libraries
cat("Loading libraries...\n")
library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)

# Source the performance management module
cat("Loading performance management module...\n")
source("modules/performance_management/performance_management_module.R")

# Create UI
cat("Creating UI...\n")
ui <- dashboardPage(
  dashboardHeader(title = "Performance Management Tool"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Performance Management", tabName = "performance", icon = icon("users-cog"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "performance", performance_management_ui("performance"))
    )
  )
)

# Create Server
cat("Creating server...\n")
server <- function(input, output, session) {
  performance_management_server("performance")
}

# Launch message
cat("🚀 Launching Performance Management Tool...\n")
cat("📊 Features included:\n")
cat("   • 9-Box Performance Matrix\n")
cat("   • Performance Appraisal Incident Integration\n")
cat("   • Role-Play Simulation with PDF Handouts\n")
cat("   • Development Guidance System\n")
cat("   • Meeting Documentation\n\n")

# Run the app with explicit options
cat("🌐 Starting server on http://localhost:3838\n")
cat("Press Ctrl+C to stop the server\n\n")

# Create and run the app
app <- shinyApp(ui = ui, server = server)
runApp(app, host = "127.0.0.1", port = 3838, launch.browser = TRUE)
