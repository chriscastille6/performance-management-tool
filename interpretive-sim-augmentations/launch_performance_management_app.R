# Launch Enhanced HRIS App with Performance Management Module
# This app includes the new 9-box performance management tool with role-play simulation

# Load required libraries
library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)
library(readxl)
library(writexl)
library(rmarkdown)
library(knitr)

# Source all modules
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hris_simulator/hris_simulator_module.R")
source("modules/budget_analysis/budget_analysis_module.R")
source("modules/financial_statements/financial_statements_module.R")
source("modules/performance_management/performance_management_module.R")
source("utils/common_functions.R")

# UI
ui <- dashboardPage(
  dashboardHeader(title = "Enhanced HRIS Analytics Suite"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("chart-line")),
      menuItem("HRIS Simulator", tabName = "hris_sim", icon = icon("database")),
      menuItem("Performance Management", tabName = "performance", icon = icon("users-cog")),
      menuItem("Budget Analysis", tabName = "budget", icon = icon("calculator")),
      menuItem("Financial Statements", tabName = "financial", icon = icon("file-invoice-dollar"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "hc_roi", enhanced_hc_roi_ui("hc_roi")),
      tabItem(tabName = "hris_sim", hris_simulator_ui("hris_sim")),
      tabItem(tabName = "performance", performance_management_ui("performance")),
      tabItem(tabName = "budget", budget_analysis_ui("budget")),
      tabItem(tabName = "financial", financial_statements_ui("financial"))
    )
  )
)

# Server
server <- function(input, output, session) {
  enhanced_hc_roi_server("hc_roi")
  hris_simulator_server("hris_sim")
  performance_management_server("performance")
  budget_analysis_server("budget")
  financial_statements_server("financial")
}

# Run the app
cat("🚀 Launching Enhanced HRIS Analytics Suite with Performance Management...\n")
cat("📊 New Features:\n")
cat("   • 9-Box Performance Matrix\n")
cat("   • Performance Appraisal Incident Integration\n") 
cat("   • Role-Play Simulation with PDF Handouts\n")
cat("   • Development Guidance System\n")
cat("   • Meeting Documentation\n\n")

shinyApp(ui = ui, server = server)
