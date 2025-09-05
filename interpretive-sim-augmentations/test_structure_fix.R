# Test script to verify the tab structure is correct
library(shiny)
library(shinydashboard)

# Source the module
source("modules/hc_roi/enhanced_hc_roi_module.R")

# Create a simple test app
ui <- dashboardPage(
  dashboardHeader(title = "Structure Test"),
  dashboardSidebar(),
  dashboardBody(
    enhanced_hc_roi_ui("test")
  )
)

server <- function(input, output, session) {
  enhanced_hc_roi_server("test")
}

# Test the app
shinyApp(ui = ui, server = server) 