# Simple Performance Management App Launcher
# Launch only the performance management module for testing

# Load required libraries
library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)
library(rmarkdown)
library(knitr)

# Source the performance management module
source("modules/performance_management/performance_management_module.R")

# Simple UI with just performance management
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

# Server
server <- function(input, output, session) {
  performance_management_server("performance")
}

# Launch message
cat("🚀 Launching Performance Management Tool...\n")
cat("📊 Features:\n")
cat("   • 9-Box Performance Matrix\n")
cat("   • Performance Appraisal Incident Integration\n")
cat("   • Role-Play Simulation with PDF Handouts\n")
cat("   • Development Guidance System\n")
cat("   • Meeting Documentation\n\n")
cat("🌐 Opening on http://localhost:3838\n\n")

# Run the app
shinyApp(ui = ui, server = server, options = list(port = 3838, host = "0.0.0.0"))
