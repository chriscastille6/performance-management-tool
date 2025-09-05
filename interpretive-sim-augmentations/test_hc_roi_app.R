# Test Enhanced HC ROI App
# Simple test app to verify the enhanced turnover cost calculator works

library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)

# Source the enhanced module
source("modules/hc_roi/enhanced_hc_roi_module.R")

# Simple UI
ui <- dashboardPage(
  dashboardHeader(title = "Enhanced HC ROI Test"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("chart-line"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "hc_roi", enhanced_hc_roi_ui("hc_roi"))
    )
  )
)

# Server
server <- function(input, output, session) {
  enhanced_hc_roi_server("hc_roi")
}

# Run the app
shinyApp(ui = ui, server = server) 