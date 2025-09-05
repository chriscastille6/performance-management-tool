library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)
library(shinyWidgets)

# Load the enhanced modules
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hc_roi/enhanced_turnover_module.R")

# UI for Standalone Human Capital Costing App
ui <- dashboardPage(
  dashboardHeader(title = "Human Capital Costing Calculator"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("info-circle")),
      menuItem("Turnover Costing", tabName = "turnover", icon = icon("user-times")),
      menuItem("Absenteeism Costing", tabName = "absenteeism", icon = icon("calendar-times")),
      menuItem("Human Capital ROI", tabName = "hcroi", icon = icon("calculator")),
      menuItem("Results Summary", tabName = "summary", icon = icon("chart-bar"))
    )
  ),
  
  dashboardBody(
    tabItems(
      # Overview Tab
      tabItem(tabName = "overview",
        fluidRow(
          box(
            title = "Welcome to Human Capital Costing Calculator",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            p("This application helps you calculate the true costs of human capital management including:"),
            tags$ul(
              tags$li("Turnover costs (separation, replacement, training, performance difference)"),
              tags$li("Absenteeism costs (direct and indirect costs)"),
              tags$li("Human Capital ROI (return on investment in human capital)")
            ),
            p("Start by navigating to the individual costing modules to input your data and calculate costs.")
          )
        ),
        fluidRow(
          box(
            title = "Quick Start Guide",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            tags$ol(
              tags$li("Go to 'Turnover Costing' to calculate employee turnover costs"),
              tags$li("Go to 'Absenteeism Costing' to calculate absence-related costs"),
              tags$li("Go to 'Human Capital ROI' to calculate overall ROI"),
              tags$li("View 'Results Summary' for an integrated view")
            )
          ),
          box(
            title = "Key Features",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            tags$ul(
              tags$li("12-step absenteeism costing methodology"),
              tags$li("Comprehensive turnover cost breakdown"),
              tags$li("Fitz-Enz HCROI methodology"),
              tags$li("Automatic cost integration between modules"),
              tags$li("Exportable results and reports")
            )
          )
        )
      ),
      
      # Turnover Costing Tab
      tabItem(tabName = "turnover",
        h2("Turnover Costing Calculator"),
        p("Calculate the comprehensive costs associated with employee turnover including separation, replacement, training, and performance difference costs."),
        enhanced_turnover_ui("turnover_module")
      ),
      
      # Absenteeism Costing Tab
      tabItem(tabName = "absenteeism",
        h2("Absenteeism Costing Calculator"),
        p("Calculate the direct and indirect costs of employee absenteeism using the 12-step methodology."),
        enhanced_hc_roi_ui("absenteeism_module")
      ),
      
      # HCROI Tab
      tabItem(tabName = "hcroi",
        h2("Human Capital ROI Calculator"),
        p("Calculate the return on investment in human capital using Jack Fitz-Enz methodology."),
        enhanced_hc_roi_ui("hcroi_module")
      ),
      
      # Results Summary Tab
      tabItem(tabName = "summary",
        h2("Results Summary"),
        fluidRow(
          box(
            title = "Cost Summary",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            verbatimTextOutput("cost_summary")
          )
        ),
        fluidRow(
          box(
            title = "Turnover Costs",
            status = "warning",
            solidHeader = TRUE,
            width = 6,
            verbatimTextOutput("turnover_summary")
          ),
          box(
            title = "Absenteeism Costs",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            verbatimTextOutput("absenteeism_summary")
          )
        ),
        fluidRow(
          box(
            title = "Human Capital ROI",
            status = "success",
            solidHeader = TRUE,
            width = 12,
            verbatimTextOutput("hcroi_summary")
          )
        )
      )
    )
  )
)

# Server for Standalone Human Capital Costing App
server <- function(input, output, session) {
  
  # Initialize the enhanced modules
  turnover_results <- enhanced_turnover_server("turnover_module")
  enhanced_hc_roi_server("absenteeism_module")
  enhanced_hc_roi_server("hcroi_module")
  
  # Results Summary Outputs
  output$cost_summary <- renderPrint({
    cat("=== HUMAN CAPITAL COSTING SUMMARY ===\n\n")
    
    # Turnover costs
    if (!is.null(turnover_results$total_cost)) {
      turnover_costs <- turnover_results$total_cost()
      if (!is.null(turnover_costs) && turnover_costs > 0) {
        cat("TURNOVER COSTS: $", format(round(turnover_costs, 2), big.mark = ","), "\n")
      } else {
        cat("TURNOVER COSTS: Not calculated\n")
      }
    } else {
      cat("TURNOVER COSTS: Not calculated\n")
    }
    
    cat("\nAbsenteeism and HCROI costs are calculated in their respective tabs.\n")
    cat("This summary will be enhanced in future versions.\n")
  })
  
  output$turnover_summary <- renderPrint({
    if (!is.null(turnover_results$total_cost)) {
      turnover_costs <- turnover_results$total_cost()
      if (!is.null(turnover_costs) && turnover_costs > 0) {
        cat("Total Turnover Costs:\n")
        cat("$", format(round(turnover_costs, 2), big.mark = ","), "\n\n")
        
        if (!is.null(turnover_results$cost_per_employee)) {
          cost_per_emp <- turnover_results$cost_per_employee()
          cat("Cost per Employee:\n")
          cat("$", format(round(cost_per_emp, 2), big.mark = ","), "\n")
        }
      } else {
        cat("No turnover costs calculated yet.\n")
        cat("Go to 'Turnover Costing' tab to calculate costs.")
      }
    } else {
      cat("No turnover costs calculated yet.\n")
      cat("Go to 'Turnover Costing' tab to calculate costs.")
    }
  })
  
  output$absenteeism_summary <- renderPrint({
    cat("Absenteeism costs are calculated in the 'Absenteeism Costing' tab.\n")
    cat("Use that tab to input your organization's data and calculate costs.")
  })
  
  output$hcroi_summary <- renderPrint({
    cat("Human Capital ROI is calculated in the 'Human Capital ROI' tab.\n")
    cat("Use that tab to input your organization's financial data and calculate ROI.")
  })
}

# Run the app
shinyApp(ui = ui, server = server)
