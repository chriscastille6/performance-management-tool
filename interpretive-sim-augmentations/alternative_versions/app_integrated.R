# HRIS Web App for Interpretive Simulations HRManagement
# Integrated application with modular components

library(shiny)
library(shinydashboard)
library(plotly)
library(readxl)
library(dplyr)
library(tidyr)
library(DT)
library(shinyWidgets)
library(networkD3)
library(rmarkdown)
library(knitr)
library(lubridate)

# Source utility functions
source("utils/common_functions.R")

# Source modules
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hris_simulator/hris_simulator_module.R")
source("modules/budget_analysis/budget_analysis_module.R")
source("modules/financial_statements/financial_statements_module.R")

# UI
ui <- dashboardPage(
  dashboardHeader(
    title = "HRIS Analytics Suite", 
    titleWidth = 300
  ),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview Dashboard", tabName = "overview", icon = icon("dashboard")),
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("calculator")),
      menuItem("HRIS Simulator", tabName = "hris_sim", icon = icon("users")),
      menuItem("Budget Analysis", tabName = "budget_analysis", icon = icon("sitemap")),
      menuItem("Financial Statements", tabName = "financial_statements", icon = icon("chart-line")),
      menuItem("Data Upload", tabName = "upload", icon = icon("upload")),
      menuItem("Legacy Features", tabName = "legacy", icon = icon("archive"),
        menuSubItem("Staffing Analysis", tabName = "staffing"),
        menuSubItem("Compensation Analysis", tabName = "compensation"),
        menuSubItem("Training Analysis", tabName = "training"),
        menuSubItem("Administrative Costs", tabName = "admin")
      )
    )
  ),
  
  dashboardBody(
    tabItems(
      # Overview Dashboard Tab
      tabItem(tabName = "overview",
        fluidRow(
          box(
            title = "User Information",
            textInput("user_name", "Your Name:", value = "Boudreaux Thibodaux", placeholder = "Enter your name"),
            p("This name will be included in all exported reports for assignment verification."),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Welcome to HRIS Analytics Suite",
            p("This comprehensive tool augments the Interpretive Simulations HRManagement simulation by providing:"),
            tags$ul(
              tags$li("Human Capital ROI analysis with turnover and absenteeism cost tracking"),
              tags$li("Interactive HRIS simulator with realistic employee data generation"),
              tags$li("Modern budget analysis with Sankey diagrams and priority-action alignment"),
              tags$li("Financial statements that integrate with simulation parameters")
            ),
            p("Use the sidebar menu to explore each module and enhance your learning experience."),
            width = 12
          )
        ),
        fluidRow(
          infoBox("Human Capital ROI", "Track costs and returns", icon = icon("calculator"), color = "blue", width = 3),
          infoBox("HRIS Simulator", "Interactive employee data", icon = icon("users"), color = "green", width = 3),
          infoBox("Budget Analysis", "Sankey visualizations", icon = icon("sitemap"), color = "purple", width = 3),
          infoBox("Financial Statements", "Integrated reporting", icon = icon("chart-line"), color = "orange", width = 3)
        ),
        fluidRow(
          box(
            title = "Quick Start Guide",
            p("1. Start with the HRIS Simulator to generate realistic employee data"),
            p("2. Use the Budget Analysis module to explore budget allocations and priorities"),
            p("3. Calculate Human Capital ROI to understand the financial impact of HR decisions"),
            p("4. Generate Financial Statements to see the complete business picture"),
            width = 12
          )
        )
      ),
      
      # Human Capital ROI Tab
      tabItem(tabName = "hc_roi",
        enhanced_hc_roi_ui("hc_roi")
      ),
      
      # HRIS Simulator Tab
      tabItem(tabName = "hris_sim",
        fluidRow(
          box(
            title = "Export Report",
            downloadButton("export_hris_pdf", "Export HRIS Report (PDF)", class = "btn-success"),
            p("Generate a comprehensive PDF report of your HRIS simulation data"),
            width = 12
          )
        ),
        hris_simulator_ui("hris_simulator_module")
      ),
      
      # Budget Analysis Tab
      tabItem(tabName = "budget_analysis",
        fluidRow(
          box(
            title = "Export Report",
            downloadButton("export_budget_pdf", "Export Budget Report (PDF)", class = "btn-success"),
            p("Generate a comprehensive PDF report of your budget analysis"),
            width = 12
          )
        ),
        budget_analysis_ui("budget_analysis_module")
      ),
      
      # Financial Statements Tab
      tabItem(tabName = "financial_statements",
        fluidRow(
          box(
            title = "Export Report",
            downloadButton("export_financial_pdf", "Export Financial Report (PDF)", class = "btn-success"),
            p("Generate a comprehensive PDF report of your financial statements"),
            width = 12
          )
        ),
        financial_statements_ui("financial_statements_module")
      ),
      
      # Data Upload Tab
      tabItem(tabName = "upload",
        fluidRow(
          box(
            title = "Upload Excel Data",
            fileInput("file", "Choose Excel file",
                     accept = c(".xlsx", ".xls")),
            actionButton("analyze", "Analyze Data", class = "btn-primary"),
            width = 6
          ),
          box(
            title = "Sample Data",
            actionButton("load_sample", "Load Sample Data", class = "btn-success"),
            p("Load sample HR data to explore the application"),
            width = 6
          )
        ),
        fluidRow(
          box(
            title = "Data Preview",
            DTOutput("data_preview"),
            width = 12
          )
        )
      ),
      
      # Legacy Features - Staffing Analysis
      tabItem(tabName = "staffing",
        fluidRow(
          box(
            title = "Staffing Analysis",
            p("This is a legacy feature. For enhanced staffing analysis, use the HRIS Simulator module."),
            width = 12
          )
        )
      ),
      
      # Legacy Features - Compensation Analysis
      tabItem(tabName = "compensation",
        fluidRow(
          box(
            title = "Compensation Analysis",
            p("This is a legacy feature. For enhanced compensation analysis, use the HRIS Simulator module."),
            width = 12
          )
        )
      ),
      
      # Legacy Features - Training Analysis
      tabItem(tabName = "training",
        fluidRow(
          box(
            title = "Training Analysis",
            p("This is a legacy feature. For enhanced training analysis, use the Budget Analysis module."),
            width = 12
          )
        )
      ),
      
      # Legacy Features - Administrative Costs
      tabItem(tabName = "admin",
        fluidRow(
          box(
            title = "Administrative Costs",
            p("This is a legacy feature. For enhanced cost analysis, use the Financial Statements module."),
            width = 12
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  # Initialize modules
  hc_roi_results <- enhanced_hc_roi_server("hc_roi", user_name = user_name())
  hris_sim_results <- hris_simulator_server("hris_simulator_module")
  budget_results <- budget_analysis_server("budget_analysis_module")
  financial_results <- financial_statements_server("financial_statements_module")
  
  # Reactive values for data
  data <- reactiveVal(NULL)
  
  # Get user name with default
  user_name <- reactive({
    if (is.null(input$user_name) || input$user_name == "") {
      "Boudreaux Thibodaux"
    } else {
      input$user_name
    }
  })
  
  # Get current date
  current_date <- reactive({
    format(Sys.Date(), "%B %d, %Y")
  })
  
  # PDF Export Functions
  
  # HRIS Simulator PDF Export
  output$export_hris_pdf <- downloadHandler(
    filename = function() {
      paste0("HRIS_Simulator_Report_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      rmd_content <- paste0('
---
title: "HRIS Simulator Analysis Report"
author: "', user_name(), '"
date: "', current_date(), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# HRIS Simulator Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', current_date(), '

## Executive Summary

This report provides analysis of simulated HRIS data generated for the Interpretive Simulations HRManagement simulation. The simulation utilizes realistic parameters and methodologies to create authentic HR analytics scenarios.

## Data Overview

The HRIS Simulator generates realistic employee data including:
- Demographics and personal information
- Compensation and benefits data
- Performance metrics
- Training and development records
- Turnover and retention data

## Key Insights

### Employee Demographics
- Comprehensive workforce composition analysis
- Diversity and inclusion metrics
- Age and tenure distribution

### Compensation Analysis
- Salary ranges and distributions
- Benefits utilization
- Pay equity analysis

### Performance Metrics
- Individual and team performance data
- Goal achievement tracking
- Performance improvement trends

## Simulation Parameters

- **Data Generation:** Realistic employee profiles based on industry standards
- **Time Period:** Configurable simulation periods
- **Metrics:** Comprehensive HR analytics following established methodologies

## Recommendations

1. **Data Quality:** Ensure accurate input parameters for realistic simulation
2. **Analysis Depth:** Explore multiple dimensions of the generated data
3. **Scenario Planning:** Test different HR strategies and their impacts
4. **Benchmarking:** Compare simulation results with industry standards

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

---
*Report generated automatically by HRIS Analytics Suite*
')
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # Budget Analysis PDF Export
  output$export_budget_pdf <- downloadHandler(
    filename = function() {
      paste0("Budget_Analysis_Report_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      rmd_content <- paste0('
---
title: "Budget Analysis Report"
author: "', user_name(), '"
date: "', current_date(), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Budget Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', current_date(), '

## Executive Summary

This report provides comprehensive budget analysis for HR initiatives and organizational spending priorities. The analysis incorporates strategic HR management principles and financial optimization methodologies.

## Budget Components

### HR Budget Allocation
- **Recruitment and Selection:** Budget for hiring processes
- **Training and Development:** Employee learning and skill development
- **Compensation and Benefits:** Total rewards programs
- **Employee Relations:** Workplace culture and engagement initiatives
- **HR Technology:** Systems and tools investment

### Priority-Action Alignment
- **Strategic Priorities:** Alignment with organizational goals
- **Resource Allocation:** Optimal distribution of budget resources
- **ROI Analysis:** Return on investment for each budget category

## Key Findings

### Budget Distribution
- Analysis of current budget allocation across HR functions
- Identification of areas for optimization
- Recommendations for resource reallocation

### Strategic Alignment
- Assessment of budget alignment with organizational priorities
- Gap analysis between current and optimal allocation
- Action plan for improvement

## Recommendations

1. **Optimize Allocation:** Reallocate resources based on strategic priorities
2. **Monitor ROI:** Track return on investment for each budget category
3. **Continuous Review:** Regular assessment of budget effectiveness
4. **Stakeholder Engagement:** Ensure alignment with organizational goals

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

---
*Report generated automatically by HRIS Analytics Suite*
')
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # Financial Statements PDF Export
  output$export_financial_pdf <- downloadHandler(
    filename = function() {
      paste0("Financial_Statements_Report_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      rmd_content <- paste0('
---
title: "Financial Statements Report"
author: "', user_name(), '"
date: "', current_date(), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Financial Statements Report

**Generated by:** ', user_name(), '  
**Date:** ', current_date(), '

## Executive Summary

This report provides comprehensive financial analysis including income statements, balance sheets, and cash flow statements integrated with HR metrics. The analysis follows established financial reporting standards and human capital measurement methodologies.

## Financial Overview

### Income Statement
- **Revenue Analysis:** Top-line performance and growth
- **Cost Structure:** Breakdown of operational expenses
- **Profitability Metrics:** Gross margin, operating margin, net margin

### Balance Sheet
- **Asset Management:** Current and long-term assets
- **Liability Structure:** Current and long-term obligations
- **Equity Position:** Shareholder equity and retained earnings

### Cash Flow Statement
- **Operating Cash Flow:** Cash generated from operations
- **Investing Activities:** Capital expenditures and investments
- **Financing Activities:** Debt and equity transactions

## HR Integration

### Human Capital Metrics
- **Employee Costs:** Total compensation and benefits
- **Productivity Measures:** Revenue per employee
- **Investment Analysis:** Training and development ROI

### Key Ratios
- **Human Capital ROI:** Return on human capital investment
- **Employee Productivity:** Output per employee
- **Cost per Hire:** Recruitment efficiency metrics

## Analysis and Insights

### Financial Performance
- Assessment of overall financial health
- Trend analysis and forecasting
- Benchmarking against industry standards

### Strategic Implications
- Impact of HR decisions on financial performance
- Recommendations for optimization
- Risk assessment and mitigation strategies

## Recommendations

1. **Financial Optimization:** Identify opportunities for cost reduction
2. **HR Investment:** Strategic allocation of human capital resources
3. **Performance Monitoring:** Regular assessment of key metrics
4. **Strategic Alignment:** Ensure HR and financial goals are aligned

## References

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # Load sample data
  observeEvent(input$load_sample, {
    sample_data <- generate_sample_data(100)
    data(sample_data)
    
    showNotification("Sample data loaded successfully!", type = "success")
  })
  
  # Upload and analyze data
  observeEvent(input$analyze, {
    req(input$file)
    
    tryCatch({
      uploaded_data <- read_excel(input$file$datapath)
      data(uploaded_data)
      
      showNotification("Data uploaded and analyzed successfully!", type = "success")
    }, error = function(e) {
      showNotification(paste("Error uploading file:", e$message), type = "error")
    })
  })
  
  # Data preview
  output$data_preview <- renderDT({
    req(data())
    
    datatable(data(),
              options = list(pageLength = 10, scrollX = TRUE),
              rownames = FALSE)
  })
  
  # Session info for debugging
  session$onSessionEnded(function() {
    cat("Session ended\n")
  })
}

# Run the application
shinyApp(ui = ui, server = server) 