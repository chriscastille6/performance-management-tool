# Enhanced HRIS App - Using Enhanced HC ROI Module
# This app focuses on the enhanced human capital ROI functionality

library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)

# Source the enhanced HC ROI module
source("modules/hc_roi/enhanced_hc_roi_module.R")

# UI
ui <- dashboardPage(
  dashboardHeader(title = "Enhanced HRIS Analytics"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("chart-line")),
      menuItem("About", tabName = "about", icon = icon("info-circle"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "hc_roi",
        enhanced_hc_roi_ui("hc_roi")
      ),
      tabItem(tabName = "about",
        fluidRow(
          box(
            title = "Enhanced HRIS Analytics Suite",
            width = 12,
            p("This application provides comprehensive Human Capital ROI analysis using advanced visualization techniques."),
            p("Key Features:"),
            tags$ul(
              tags$li("Turnover Cost Calculator with detailed breakdowns"),
              tags$li("Absenteeism Cost Analysis using 12-step methodology"),
              tags$li("Human Capital ROI with Sankey diagram visualization"),
              tags$li("PDF report generation with academic references"),
              tags$li("Tableau 10 color scheme for professional presentation")
            ),
            p("The enhanced module replaces pie charts with Sankey diagrams to better visualize cost flows and relationships.")
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  # Call the enhanced HC ROI module
  enhanced_hc_roi_server("hc_roi")
}

# Run the app
shinyApp(ui = ui, server = server) 