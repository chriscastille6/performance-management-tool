# Launch Enhanced HRIS Augmentation App
# This app includes enhanced turnover cost calculator matching teaching materials exactly

# Load required libraries
library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)
library(readxl)
library(writexl)

# Source all modules
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hris_simulator/hris_simulator_module.R")
source("modules/budget_analysis/budget_analysis_module.R")
source("modules/financial_statements/financial_statements_module.R")
source("utils/common_functions.R")

# UI
ui <- dashboardPage(
  dashboardHeader(title = "Enhanced HRIS Augmentation App"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("chart-line")),
      menuItem("HRIS Simulator", tabName = "hris_sim", icon = icon("database")),
      menuItem("Budget Analysis", tabName = "budget", icon = icon("calculator")),
      menuItem("Financial Statements", tabName = "financial", icon = icon("file-invoice-dollar"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "hc_roi", enhanced_hc_roi_ui("hc_roi")),
      tabItem(tabName = "hris_sim", hris_simulator_ui("hris_sim")),
      tabItem(tabName = "budget", budget_analysis_ui("budget")),
      tabItem(tabName = "financial", financial_statements_ui("financial"))
    )
  )
)

# Server
server <- function(input, output, session) {
  callModule(enhanced_hc_roi_server, "hc_roi")
  callModule(hris_simulator_server, "hris_sim")
  callModule(budget_analysis_server, "budget")
  callModule(financial_statements_server, "financial")
}

# Run the app
shinyApp(ui = ui, server = server) 