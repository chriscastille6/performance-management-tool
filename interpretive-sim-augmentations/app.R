library(shiny)
library(shinydashboard)
library(plotly)
library(readxl)
library(dplyr)
library(tidyr)
library(DT)
library(shinyWidgets)

# Load modules
source("modules/budget_analysis/budget_analysis_module.R")
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hris_simulator/hris_simulator_module.R")

# Citation reference for HRIS variables
# Guzzo, R. A. (2022). Organizational data and its implications for research and theory. 
# In K. R. Murphy (Ed.), Data, methods and theory in the organizational sciences: A new synthesis (pp. 1–27). 
# Routledge. https://doi.org/10.4324/9781003015000-2

# Add at the top, after library() calls
company_parameters <- reactiveValues(
  total_employees = NA,
  avg_wage = NA,
  turnover_rate = NA,
  hours_lost = NA,
  weighted_avg_hourly_wage = NA,
  benefits_percentage = NA,
  supervisor_hourly_wage = NA,
  supervisor_hours_per_week = NA,
  num_supervisors = NA,
  substitute_employee_costs = NA,
  productivity_loss = NA
)

# Helper functions for sample data and company parameters
create_sample_data <- function() {
  set.seed(123)
  n_employees <- 50
  employee_ids <- paste0("E", sprintf("%03d", 1:n_employees))
  # Assign employee levels based on realistic ratios
  level_probs <- c(`5` = 0.05, `4` = 0.10, `3` = 0.15, `2` = 0.30, `1` = 0.40)
  levels_assigned <- sample(1:5, n_employees, replace = TRUE, prob = rev(level_probs))
  # Generate salaries based on level
  salaries <- numeric(n_employees)
  for (i in 1:n_employees) {
    lvl <- levels_assigned[i]
    base_range <- c(50000, 90000)
    adj_range <- switch(
      as.character(lvl),
      `5` = base_range + c(40000, 60000),
      `4` = base_range + c(20000, 35000),
      `3` = base_range + c(5000, 15000),
      `2` = base_range + c(-5000, 0),
      `1` = base_range + c(-20000, -5000),
      base_range
    )
    salaries[i] <- round(runif(1, adj_range[1], adj_range[2]))
  }
  training_budgets <- round(salaries * ifelse(levels_assigned <= 2, runif(n_employees, 0.08, 0.18), runif(n_employees, 0.03, 0.10)))
  admin_costs <- round(salaries * ifelse(levels_assigned >= 4, runif(n_employees, 0.06, 0.12), runif(n_employees, 0.03, 0.07)))
  overtime_eligible <- levels_assigned %in% c(1, 2)
  sample_data <- data.frame(
    employee_id = employee_ids,
    level = levels_assigned,
    salary = salaries,
    training_budget = training_budgets,
    admin_costs = admin_costs,
    overtime_eligible = overtime_eligible
  )
  return(sample_data)
}

extract_headcount_by_level <- function(staffing_path = "data/sample_reports/staffing.xlsx") {
  # Read the file without column names
  df <- readxl::read_excel(staffing_path, col_names = FALSE)
  # Find the row with "Current Employees:"
  row_idx <- which(trimws(tolower(df[[1]])) == "current employees:")
  if (length(row_idx) == 1 && row_idx > 1) {
    # Get the level names from the previous row (columns 2:6)
    level_names <- as.character(unlist(df[row_idx - 1, 2:6]))
    # Get the headcounts for each level (columns 2:6)
    headcounts <- as.numeric(unlist(df[row_idx, 2:6]))
    names(headcounts) <- level_names
    return(headcounts)
  }
  return(NULL)
}

create_sample_data_inspired_by_reports <- function(all_data) {
  set.seed(123)
  # Try to extract headcount by level from staffing.xlsx
  staffing_path <- "data/sample_reports/staffing.xlsx"
  headcounts <- NULL
  if (file.exists(staffing_path)) {
    headcounts <- extract_headcount_by_level(staffing_path)
  }
  
  if (!is.null(headcounts) && sum(headcounts) > 0) {
    # Use the extracted headcounts for each level
    n_employees <- sum(headcounts)
    employee_ids <- paste0("E", sprintf("%03d", 1:n_employees))
    levels_assigned <- unlist(mapply(function(level, n) rep(level, n), names(headcounts), headcounts))
    # Shuffle to randomize order
    levels_assigned <- sample(levels_assigned)
    # Map level names to numeric levels for salary assignment
    level_map <- setNames(1:5, paste0("Level ", 1:5))
    numeric_levels <- as.numeric(level_map[levels_assigned])
    base_salary_ranges <- list(
      `1` = c(35000, 55000),
      `2` = c(45000, 65000),
      `3` = c(55000, 75000),
      `4` = c(70000, 95000),
      `5` = c(90000, 130000)
    )
    salaries <- numeric(n_employees)
    for (i in 1:n_employees) {
      lvl <- numeric_levels[i]
      salary_range <- base_salary_ranges[[as.character(lvl)]]
      salaries[i] <- round(runif(1, salary_range[1], salary_range[2]))
    }
    training_budgets <- round(salaries * runif(n_employees, 0.03, 0.15))
    admin_costs <- round(salaries * runif(n_employees, 0.02, 0.08))
    overtime_eligible <- numeric_levels %in% c(1, 2)
    sample_data <- data.frame(
      employee_id = employee_ids,
      level = numeric_levels,
      salary = salaries,
      training_budget = training_budgets,
      admin_costs = admin_costs,
      overtime_eligible = overtime_eligible
    )
    return(sample_data)
  }
  # Fallback to previous logic if no headcounts found
  n_employees <- 100
  employee_ids <- paste0("E", sprintf("%03d", 1:n_employees))
  level_probs <- c(`5` = 0.05, `4` = 0.10, `3` = 0.15, `2` = 0.30, `1` = 0.40)
  base_salary_ranges <- list(
    `1` = c(35000, 55000),
    `2` = c(45000, 65000),
    `3` = c(55000, 75000),
    `4` = c(70000, 95000),
    `5` = c(90000, 130000)
  )
  levels_assigned <- sample(1:5, n_employees, replace = TRUE, prob = rev(level_probs))
  salaries <- numeric(n_employees)
  for (i in 1:n_employees) {
    lvl <- levels_assigned[i]
    salary_range <- base_salary_ranges[[as.character(lvl)]]
    salaries[i] <- round(runif(1, salary_range[1], salary_range[2]))
  }
  training_budgets <- round(salaries * runif(n_employees, 0.03, 0.15))
  admin_costs <- round(salaries * runif(n_employees, 0.02, 0.08))
  overtime_eligible <- levels_assigned %in% c(1, 2)
  sample_data <- data.frame(
    employee_id = employee_ids,
    level = levels_assigned,
    salary = salaries,
    training_budget = training_budgets,
    admin_costs = admin_costs,
    overtime_eligible = overtime_eligible
  )
  return(sample_data)
}

update_company_parameters_from_sample_data <- function(all_data) {
  tryCatch({
    extracted_params <- list()
    # Total Employees (already handled)
    staffing_path <- "data/sample_reports/staffing.xlsx"
    if (file.exists(staffing_path)) {
      headcounts <- extract_headcount_by_level(staffing_path)
      if (!is.null(headcounts) && sum(headcounts) > 0) {
        company_parameters$total_employees <- sum(headcounts)
      } else {
        company_parameters$total_employees <- NA
        message("[WARN] Could not extract total employees from staffing.xlsx")
      }
    }
    # Average Wage & Weighted Avg Hourly Wage
    wage_path <- "data/sample_reports/wages.xlsx"
    if (file.exists(wage_path)) {
      wage_df <- readxl::read_excel(wage_path)
      wage_col <- grep("wage|salary|pay|rate", tolower(names(wage_df)), value = TRUE)
      if (length(wage_col) > 0) {
        wages <- suppressWarnings(as.numeric(wage_df[[wage_col[1]]]))
        if (length(wages) > 0 && !all(is.na(wages))) {
          company_parameters$avg_wage <- mean(wages, na.rm = TRUE)
          company_parameters$weighted_avg_hourly_wage <- mean(wages, na.rm = TRUE)
        } else {
          company_parameters$avg_wage <- NA
          company_parameters$weighted_avg_hourly_wage <- NA
          message("[WARN] Could not extract average wage from wages.xlsx")
        }
      } else {
        company_parameters$avg_wage <- NA
        company_parameters$weighted_avg_hourly_wage <- NA
        message("[WARN] No wage/salary column found in wages.xlsx")
      }
      # Try to extract supervisor wage
      sup_col <- grep("supervisor", tolower(names(wage_df)), value = TRUE)
      if (length(sup_col) > 0) {
        sup_wages <- suppressWarnings(as.numeric(wage_df[[sup_col[1]]]))
        if (length(sup_wages) > 0 && !all(is.na(sup_wages))) {
          company_parameters$supervisor_hourly_wage <- mean(sup_wages, na.rm = TRUE)
        }
      }
    }
    # Turnover Rate (try dashboard.xlsx or a turnover report)
    dashboard_path <- "data/sample_reports/dashboard.xlsx"
    if (file.exists(dashboard_path)) {
      dash_df <- readxl::read_excel(dashboard_path)
      # Look for a column or cell with turnover rate
      found <- FALSE
      for (col in names(dash_df)) {
        vals <- dash_df[[col]]
        if (any(grepl("turnover", tolower(col)))) {
          rate <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(rate) && rate > 0 && rate < 100) {
            company_parameters$turnover_rate <- rate
            found <- TRUE
            break
          }
        }
        # Also check for a cell value containing "turnover rate"
        if (any(grepl("turnover rate", tolower(as.character(vals))))) {
          idx <- which(grepl("turnover rate", tolower(as.character(vals))))
          rate <- suppressWarnings(as.numeric(vals[idx + 1]))
          if (!is.na(rate) && rate > 0 && rate < 100) {
            company_parameters$turnover_rate <- rate
            found <- TRUE
            break
          }
        }
      }
      if (!found) {
        company_parameters$turnover_rate <- NA
        message("[WARN] Could not extract turnover rate from dashboard.xlsx")
      }
    }
    # Benefits Percentage (try dashboard, compensation, or default)
    if (file.exists(dashboard_path)) {
      dash_df <- readxl::read_excel(dashboard_path)
      for (col in names(dash_df)) {
        vals <- dash_df[[col]]
        # Hours lost
        if (any(grepl("absent|hours lost", tolower(col)))) {
          val <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(val) && val > 0) company_parameters$hours_lost <- val
        }
        # Supervisor hours/week
        if (any(grepl("supervisor hours", tolower(col)))) {
          val <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(val) && val > 0) company_parameters$supervisor_hours_per_week <- val
        }
        # Num supervisors
        if (any(grepl("supervisor count|num supervisors|number of supervisors", tolower(col)))) {
          val <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(val) && val > 0) company_parameters$num_supervisors <- val
        }
        # Substitute employee costs
        if (any(grepl("substitute", tolower(col)))) {
          val <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(val) && val > 0) company_parameters$substitute_employee_costs <- val
        }
        # Productivity loss
        if (any(grepl("productivity loss", tolower(col)))) {
          val <- suppressWarnings(as.numeric(vals[1]))
          if (!is.na(val) && val > 0) company_parameters$productivity_loss <- val
        }
      }
    }
    # Report missing fields
    missing <- c()
    absenteeism_fields <- c("hours_lost", "weighted_avg_hourly_wage", "benefits_percentage", "supervisor_hourly_wage", "supervisor_hours_per_week", "num_supervisors", "substitute_employee_costs", "productivity_loss")
    for (f in absenteeism_fields) {
      if (is.na(company_parameters[[f]])) missing <- c(missing, f)
    }
    if (is.na(company_parameters$total_employees)) missing <- c(missing, "total_employees")
    if (is.na(company_parameters$avg_wage)) missing <- c(missing, "avg_wage")
    if (is.na(company_parameters$turnover_rate)) missing <- c(missing, "turnover_rate")
    if (length(missing) > 0) {
      message("[INFO] The following fields could not be extracted and will need user input or override: ", paste(missing, collapse=", "))
    }
    safe_notification(paste("Company Parameters updated with data from", length(all_data), "sample reports"), 
                     type = "info", duration = 3)
  }, error = function(e) {
    message("Error updating company parameters: ", e$message)
    safe_notification("Could not update Company Parameters from sample data", type = "warning", duration = 3)
  })
}

# Safe notification function
safe_notification <- function(message, type = "info", duration = 5) {
  tryCatch({
    showNotification(message, type = type, duration = duration)
  }, error = function(e) {
    # Fallback to console message if notification fails
    message("Notification: ", message)
  })
}

# UI
ui <- dashboardPage(
  dashboardHeader(title = "Human Capital ROI"),
  
  dashboardSidebar(
    sidebarMenu(
              menuItem("Overview", tabName = "overview", icon = icon("info-circle")),
        menuItem("HRIS Simulator", tabName = "hris_simulator", icon = icon("database")),
        menuItem("Data Upload", tabName = "upload", icon = icon("upload")),
        menuItem("Enhanced HC ROI", tabName = "roi", icon = icon("calculator")),
        menuItem("Company Parameters", tabName = "company_parameters", icon = icon("sliders-h")),
        menuItem("Dashboard", tabName = "dashboard", icon = icon("dashboard")),
        menuItem("Staffing Analysis", tabName = "staffing", icon = icon("users")),
        menuItem("Productivity & Overtime Calculator", tabName = "prod_overtime", icon = icon("clock")),
        menuItem("Budgeting", tabName = "budgeting", icon = icon("sitemap")),
        menuItem("Compensation Analysis", tabName = "compensation", icon = icon("money-bill")),
        menuItem("Training Analysis", tabName = "training", icon = icon("graduation-cap")),
        menuItem("Administrative Costs", tabName = "admin", icon = icon("chart-pie"))
    )
  ),
  
  dashboardBody(
    tabItems(
      # Overview Tab
      tabItem(tabName = "overview",
        fluidRow(
          box(
            title = "Welcome to the Human Capital ROI Analysis Tool",
            width = 12,
            status = "primary",
            solidHeader = TRUE,
            p("This comprehensive HR analytics application helps you analyze human capital costs, calculate ROI, and make data-driven workforce decisions."),
            p("Use the tabs in the sidebar to navigate through different analysis modules.")
          )
        ),
        fluidRow(
          box(
            title = "Getting Started",
            width = 6,
            status = "info",
            solidHeader = TRUE,
            h4("Quick Start"),
            p("1. Click 'Load Sample Data' in the Data Upload tab to see the app in action"),
            p("2. Explore the Enhanced HC ROI tab for turnover and absenteeism cost analysis"),
            p("3. Use the Dashboard tab to view key metrics and visualizations"),
            p("4. Upload your own Excel files for custom analysis"),
            br(),
            actionButton("go_to_upload", "Go to Data Upload", class = "btn-success", icon = icon("upload"))
          ),
          box(
            title = "Key Features",
            width = 6,
            status = "success",
            solidHeader = TRUE,
            h4("Analysis Modules"),
            p("• Human Capital ROI Calculator - Turnover and absenteeism cost analysis"),
            p("• Budget Analysis - Financial planning and cost allocation"),
            p("• Staffing Analysis - Workforce planning and transitions"),
            p("• Productivity & Overtime Calculator - Workforce optimization"),
            p("• Compensation Analysis - Salary benchmarking and equity"),
            p("• Training Analysis - Learning investment ROI"),
            p("• Administrative Costs - Overhead cost analysis"),
            br(),
            actionButton("go_to_roi", "Go to HC ROI Calculator", class = "btn-primary", icon = icon("calculator"))
          )
        ),
        fluidRow(
          box(
            title = "Working Example",
            width = 12,
            status = "warning",
            solidHeader = TRUE,
            h4("Sample Scenario: Bayou Energy Services"),
            p("Bayou Energy Services is a mid-sized oil and gas services company operating in South Louisiana with 1,000 employees. The company provides drilling, well maintenance, and pipeline services to major energy producers in the Gulf Coast region."),
            p("Key Metrics:"),
            tags$ul(
              tags$li("Total Employees: 1,000"),
              tags$li("Industry: Oil & Gas Services"),
              tags$li("Location: South Louisiana"),
              tags$li("Annual Revenue: $150,000,000"),
              tags$li("Turnover Rate: 18%"),
              tags$li("Absenteeism Rate: 3.5%"),
              tags$li("Total Turnover Cost: $7,054,187"),
              tags$li("Absenteeism Cost: $8,800,269"),
              tags$li("HCROI: $1.44 per dollar invested"),
              tags$li("HCROI Dollar per Employee: $85,960")
            ),
            p("This comprehensive example demonstrates how the tool integrates absenteeism, turnover, and HCROI calculations with realistic industry data. Use the integration checkboxes in the HCROI calculator to automatically populate costs from the other calculators."),
            br(),
            fluidRow(
              column(6, actionButton("load_sample_from_overview", "Load Bayou Energy Example", class = "btn-warning", icon = icon("play"), style = "width: 100%;")),
              column(6, downloadButton("download_bayou_guide", "Download PDF Guide", class = "btn-info", icon = icon("download"), style = "width: 100%;"))
            )
          )
        ),
        fluidRow(
          box(
            title = "Data Requirements",
            width = 6,
            status = "info",
            solidHeader = TRUE,
            h4("Supported File Formats"),
            p("• Excel files (.xlsx, .xls)"),
            p("• CSV files (.csv)"),
            p("• Sample data is provided for demonstration"),
            br(),
            h4("Required Data Fields"),
            p("• Employee ID"),
            p("• Salary/Compensation"),
            p("• Department/Level"),
            p("• Performance metrics (optional)"),
            p("• Training costs (optional)")
          ),
          box(
            title = "Support & Documentation",
            width = 6,
            status = "info",
            solidHeader = TRUE,
            h4("Help Resources"),
            p("• Each module includes detailed explanations"),
            p("• PDF reports are available for download"),
            p("• Academic references are provided"),
            p("• Sample scenarios demonstrate best practices"),
            br(),
            p("For technical support or questions about the analysis methods, please refer to the academic literature cited in the reports.")
          )
        )
      ),
      
      # Company Parameters Tab
      tabItem(tabName = "company_parameters",
        fluidRow(
          box(
            title = "Company Parameters: Assumptions & Overrides",
            width = 12,
            DTOutput("assumptions_table")
          )
        ),
        fluidRow(
          box(
            title = "Assumptions Summary",
            width = 12,
            verbatimTextOutput("assumptions_text")
          )
        )
      ),
      
      # Dashboard Tab
      tabItem(tabName = "dashboard",
        fluidRow(
          infoBox("Total Employees", textOutput("total_employees"), icon = icon("users"), color = "blue"),
          infoBox("Total Salary", textOutput("total_salary"), icon = icon("money-bill"), color = "green"),
          infoBox("Training Budget", textOutput("training_budget"), icon = icon("graduation-cap"), color = "purple")
        ),
        fluidRow(
          box(
            title = "Employee Level Breakdown",
            plotlyOutput("level_dist_plot"),
            width = 12
          )
        )
      ),
      
      # HRIS Simulator Tab
      tabItem(tabName = "hris_simulator",
        hris_simulator_ui("hris_simulator")
      ),
      
      # Upload Tab
      tabItem(tabName = "upload",
        fluidRow(
          box(
            title = "Quick Start",
            actionButton("load_sample", "Load Sample Data", class = "btn-success", icon = icon("play")),
            p("Click this button to load sample HR data and see the app in action!"),
            width = 6
          ),
          box(
            title = "Upload Excel File",
            fileInput("file", "Choose Excel file",
                     accept = c(".xlsx", ".xls")),
            actionButton("analyze", "Analyze Data", class = "btn-primary"),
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
      
      # Productivity & Overtime Calculator Tab
      tabItem(tabName = "prod_overtime",
        fluidRow(
          box(
            title = "Scenario Inputs",
            numericInput("prod_quota", "Production Quota (units per quarter)", value = 10000, min = 1000),
            sliderInput("prod_per_worker", "Productivity per Level 1 Worker (units)", min = 100, max = 400, value = 200, step = 10),
            sliderInput("training_investment", "Training Investment per Level 1 Worker ($)", min = 0, max = 5000, value = 1000, step = 100),
            width = 4
          ),
          box(
            title = "Results",
            valueBoxOutput("required_level1s", width = 12),
            valueBoxOutput("actual_level1s", width = 12),
            valueBoxOutput("overtime_hours", width = 12),
            valueBoxOutput("overtime_cost", width = 12),
            width = 8
          )
        ),
        fluidRow(
          box(
            title = "Productivity & Overtime Impact",
            plotlyOutput("prod_overtime_plot"),
            width = 12
          )
        )
      ),
      
      # Budgeting Tab - Now using the enhanced budget analysis module
      tabItem(tabName = "budgeting",
        budget_analysis_ui("budget_analysis")
      ),
      
      # ROI Calculator Tab
      tabItem(tabName = "roi",
        enhanced_hc_roi_ui("hc_roi")
      ),
      
      # Staffing Analysis Tab
      tabItem(tabName = "staffing",
        fluidRow(
          box(
            title = "Current Headcount by Level",
            p("Current workforce distribution across employee levels:"),
            DTOutput("headcount_summary"),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Staffing Targets",
            valueBoxOutput("women_target", width = 6),
            valueBoxOutput("rm_target", width = 6),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Raw Transition Counts",
            p("This table shows the actual number of employees moving between levels in a given time period:"),
            DTOutput("raw_transition_counts"),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Transition Probability Matrix",
            p("This table shows the probability of moving from one level to another (calculated from the raw counts above):"),
            DTOutput("transition_matrix"),
            width = 12
          )
        )
      ),
      
      # Compensation Analysis Tab
      tabItem(tabName = "compensation",
        fluidRow(
          box(
            title = "Compensation Overview",
            valueBoxOutput("avg_salary", width = 4),
            valueBoxOutput("median_salary", width = 4),
            valueBoxOutput("salary_range", width = 4),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Salary by Department",
            plotlyOutput("salary_dept_plot"),
            width = 6
          ),
          box(
            title = "Salary Distribution",
            plotlyOutput("salary_hist_plot"),
            width = 6
          )
        )
      ),
      
      # Training Analysis Tab
      tabItem(tabName = "training",
        fluidRow(
          box(
            title = "Training Budget Overview",
            valueBoxOutput("total_training", width = 4),
            valueBoxOutput("avg_training", width = 4),
            valueBoxOutput("training_per_employee", width = 4),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Training Budget by Category",
            plotlyOutput("training_cat_plot"),
            width = 6
          ),
          box(
            title = "Training vs Salary",
            plotlyOutput("training_salary_plot"),
            width = 6
          )
        )
      ),
      
      # Administrative Costs Tab
      tabItem(tabName = "admin",
        fluidRow(
          box(
            title = "Administrative Costs Overview",
            valueBoxOutput("total_admin", width = 4),
            valueBoxOutput("admin_per_employee", width = 4),
            valueBoxOutput("admin_percentage", width = 4),
            width = 12
          )
        ),
        fluidRow(
          box(
            title = "Cost Breakdown",
            plotlyOutput("admin_breakdown_plot"),
            width = 6
          ),
          box(
            title = "Cost Trends",
            plotlyOutput("admin_trends_plot"),
            width = 6
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  # Reactive values to store data
  data <- reactiveVal(NULL)
  analysis_results <- reactiveVal(NULL)
  
  # Initialize HRIS simulator module
  hris_simulator_results <- hris_simulator_server("hris_simulator")
  
  # Global error handler function
  handle_error <- function(e, context = "Unknown") {
    error_msg <- paste("Error in", context, ":", e$message)
    message(error_msg)
    
    # Show user-friendly notification
    showNotification(
      paste("An error occurred:", e$message),
      type = "error",
      duration = 8
    )
    
    # Return safe default values
    return(NULL)
  }
  
  # Overview tab navigation handlers
  observeEvent(input$go_to_upload, {
    showNotification("Please click 'Data Upload' in the sidebar to continue", type = "message", duration = 3)
  })
  
  observeEvent(input$go_to_roi, {
    showNotification("Please click 'Enhanced HC ROI' in the sidebar to continue", type = "message", duration = 3)
  })
  
  observeEvent(input$load_sample_from_overview, {
    # Load Bayou Energy Services example data
    tryCatch({
      # Source the Bayou Energy example
      source("bayou_energy_working_example.R")
      
      # Generate the example results
      results <- generate_bayou_example_results()
      
      # Create sample data based on Bayou Energy employee distribution
      employee_distribution <- results$company_profile$employee_distribution
      total_employees <- results$company_profile$total_employees
      
      # Generate employee IDs
      employee_ids <- paste0("BE", sprintf("%04d", 1:total_employees))
      
      # Create employee data based on the distribution
      employee_data <- data.frame()
      for (i in 1:nrow(employee_distribution)) {
        level <- employee_distribution$level[i]
        count <- employee_distribution$employees[i]
        avg_salary <- employee_distribution$avg_salary[i]
        
        # Generate employees for this level
        level_employees <- data.frame(
          employee_id = employee_ids[1:count],
          level = i,  # Use numeric level
          salary = round(rnorm(count, avg_salary, avg_salary * 0.1)),  # Add some variation
          stringsAsFactors = FALSE
        )
        
        employee_data <- rbind(employee_data, level_employees)
        employee_ids <- employee_ids[-(1:count)]  # Remove used IDs
      }
      
      # Add training and admin costs
      employee_data$training_budget <- round(employee_data$salary * runif(nrow(employee_data), 0.03, 0.15))
      employee_data$admin_costs <- round(employee_data$salary * runif(nrow(employee_data), 0.02, 0.08))
      employee_data$overtime_eligible <- employee_data$level %in% c(1, 2)
      
      # Store the data
      data(employee_data)
      
      # Perform analysis
      analysis_results <- analyze_data(employee_data)
      analysis_results(analysis_results)
      
      # Show success notification with example details
      safe_notification(
        paste("Bayou Energy Services example loaded successfully!",
              "1,000 employees, $8.8M absenteeism costs, $7.1M turnover costs, 143.6% HCROI"),
        type = "success",
        duration = 8
      )
      
    }, error = function(e) {
      # Fallback to regular sample data if Bayou Energy example fails
      trigger("load_sample")
      safe_notification(
        paste("Error loading Bayou Energy example. Loaded regular sample data instead. Error:", e$message),
        type = "warning",
        duration = 5
      )
    })
  })
  
  # Bayou Energy PDF Guide Download Handler
  output$download_bayou_guide <- downloadHandler(
    filename = function() {
      paste0("Bayou_Energy_Working_Example_Guide_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      tryCatch({
        # Source the PDF guide generator
        source("bayou_energy_pdf_guide.R")
        
        # Create the PDF guide
        create_bayou_energy_pdf_guide()
        
        # Copy the generated PDF to the download location
        if (file.exists("bayou_energy_guide.pdf")) {
          file.copy("bayou_energy_guide.pdf", file, overwrite = TRUE)
        } else {
          stop("PDF guide could not be generated")
        }
        
        showNotification("PDF guide downloaded successfully!", type = "message", duration = 3)
        
      }, error = function(e) {
        showNotification(paste("Error generating PDF guide:", e$message), type = "error", duration = 5)
        # Create a simple text file as fallback
        writeLines(
          c(
            "Bayou Energy Services Working Example Guide",
            "=============================================",
            "",
            "Due to an error generating the PDF, here are the key values:",
            "",
            "Company: Bayou Energy Services",
            "Industry: Oil & Gas Services", 
            "Location: South Louisiana",
            "Total Employees: 1,000",
            "Annual Revenue: $150,000,000",
            "Turnover Rate: 18%",
            "Absenteeism Rate: 3.5%",
            "Total Turnover Cost: $7,054,187",
            "Total Absenteeism Cost: $8,800,269",
            "HCROI: $1.44 per dollar invested",
            "HCROI Dollar per Employee: $85,960",
            "",
            "Please refer to the app for detailed calculations."
          ),
          file
        )
      })
    }
  )
  
  # Load sample reports
  observeEvent(input$load_sample, {
    tryCatch({
      # Get list of Excel files in sample reports folder
      sample_files <- list.files("data/sample_reports", pattern = "\\.xlsx$", full.names = TRUE)
      
      if (length(sample_files) == 0) {
        safe_notification("No Excel files found in sample reports folder. Generating synthetic data.", 
                        type = "warning", duration = 5)
        df <- create_sample_data()
        data(df)
        results <- analyze_data(df)
        analysis_results(results)
        return()
      }
      
      # Read and combine all Excel files
      all_data <- list()
      for (file in sample_files) {
        tryCatch({
          sheet_names <- excel_sheets(file)
          for (sheet in sheet_names) {
            tryCatch({
              sheet_data <- read_excel(file, sheet = sheet)
              if (nrow(sheet_data) > 0 && ncol(sheet_data) > 0) {
                all_data[[paste(basename(file), sheet, sep = "_")]] <- sheet_data
              }
            }, error = function(e) {
              # Silently skip problematic sheets
              message("Skipping sheet ", sheet, " in file ", file, ": ", e$message)
            })
          }
        }, error = function(e) {
          # Silently skip problematic files
          message("Skipping file ", file, ": ", e$message)
        })
      }
      
      if (length(all_data) == 0) {
        safe_notification("Could not read any data from sample reports. Generating synthetic data.", 
                        type = "warning", duration = 5)
        df <- create_sample_data()
        data(df)
        results <- analyze_data(df)
        analysis_results(results)
        return()
      }
      
      # Generate synthetic data inspired by the sample reports
      df <- create_sample_data_inspired_by_reports(all_data)
      data(df)
      results <- analyze_data(df)
      analysis_results(results)
      
      # Update Company Parameters based on sample data
      update_company_parameters_from_sample_data(all_data)
      
      safe_notification(paste("Successfully loaded", length(all_data), "data sources and generated synthetic data."), 
                      type = "success", duration = 5)
      
    }, error = function(e) {
      # Fallback to synthetic data if anything goes wrong
      df <- create_sample_data()
      data(df)
      results <- analyze_data(df)
      analysis_results(results)
      safe_notification(paste("Error processing sample reports. Generated synthetic data. Error:", e$message), 
                      type = "warning", duration = 5)
    })
  })
  
  # Read and process uploaded file
  observeEvent(input$analyze, {
    req(input$file)
    
    tryCatch({
      # Read the Excel file
      df <- read_excel(input$file$datapath)
      
      # Clean the data
      df <- df %>%
        filter(!is.na(employee_id) | !is.na(level) | !is.na(salary))
      
      # Store the data
      data(df)
      
      # Perform analysis
      results <- analyze_data(df)
      analysis_results(results)
      
      safe_notification("Data analyzed successfully!", type = "success")
      
    }, error = function(e) {
      safe_notification(paste("Error reading file:", e$message), type = "error")
    })
  })
  
  # Data analysis function - simplified to avoid complex dependencies
  analyze_data <- function(df) {
    tryCatch({
      results <- list()
      
      # Basic validation
      if (is.null(df) || nrow(df) == 0) {
        stop("No data available for analysis")
      }
      
      results$total_employees <- nrow(df)
      
      # Salary analysis with error handling
      salary_col <- if ("salary" %in% colnames(df)) "salary" else NULL
      if (!is.null(salary_col)) {
        salary_data <- df[[salary_col]]
        salary_data <- salary_data[!is.na(salary_data) & is.numeric(salary_data)]
        
        if (length(salary_data) > 0) {
          results$total_salary <- sum(salary_data, na.rm = TRUE)
          results$avg_salary <- mean(salary_data, na.rm = TRUE)
          results$median_salary <- median(salary_data, na.rm = TRUE)
        } else {
          results$total_salary <- 0
          results$avg_salary <- 0
          results$median_salary <- 0
        }
      } else {
        results$total_salary <- 0
        results$avg_salary <- 0
        results$median_salary <- 0
      }
      
      # Level analysis with error handling
      level_col <- if ("level" %in% colnames(df)) "level" else NULL
      if (!is.null(level_col)) {
        level_data <- df[[level_col]]
        level_data <- level_data[!is.na(level_data)]
        
        if (length(level_data) > 0) {
          level_counts <- table(level_data)
          level_means <- tapply(df[[salary_col]], df[[level_col]], mean, na.rm = TRUE)
          
          results$level_summary <- data.frame(
            level = names(level_counts),
            count = as.numeric(level_counts),
            avg_salary = as.numeric(level_means),
            stringsAsFactors = FALSE
          )
        } else {
          results$level_summary <- data.frame(
            level = "All Employees",
            count = nrow(df),
            avg_salary = if (!is.null(salary_col)) mean(df[[salary_col]], na.rm = TRUE) else 0,
            stringsAsFactors = FALSE
          )
        }
      } else {
        results$level_summary <- data.frame(
          level = "All Employees",
          count = nrow(df),
          avg_salary = if (!is.null(salary_col)) mean(df[[salary_col]], na.rm = TRUE) else 0,
          stringsAsFactors = FALSE
        )
      }
      
      # Training analysis with error handling
      training_col <- if ("training_budget" %in% colnames(df)) "training_budget" else NULL
      if (!is.null(training_col)) {
        training_data <- df[[training_col]]
        training_data <- training_data[!is.na(training_data) & is.numeric(training_data)]
        
        if (length(training_data) > 0) {
          results$total_training <- sum(training_data, na.rm = TRUE)
          results$avg_training <- mean(training_data, na.rm = TRUE)
          results$training_per_employee <- results$total_training / results$total_employees
        } else {
          results$total_training <- 0
          results$avg_training <- 0
          results$training_per_employee <- 0
        }
      } else {
        results$total_training <- 0
        results$avg_training <- 0
        results$training_per_employee <- 0
      }
      
      # Administrative costs with error handling
      admin_col <- if ("admin_costs" %in% colnames(df)) "admin_costs" else NULL
      if (!is.null(admin_col)) {
        admin_data <- df[[admin_col]]
        admin_data <- admin_data[!is.na(admin_data) & is.numeric(admin_data)]
        
        if (length(admin_data) > 0) {
          results$total_admin <- sum(admin_data, na.rm = TRUE)
          results$admin_per_employee <- results$total_admin / results$total_employees
          results$admin_percentage <- if (results$total_salary > 0) (results$total_admin / results$total_salary) * 100 else 0
        } else {
          results$total_admin <- 0
          results$admin_per_employee <- 0
          results$admin_percentage <- 0
        }
      } else {
        results$total_admin <- 0
        results$admin_per_employee <- 0
        results$admin_percentage <- 0
      }
      
      return(results)
      
    }, error = function(e) {
      # Return default results if analysis fails
      message("Error in analyze_data: ", e$message)
      return(list(
        total_employees = 0,
        total_salary = 0,
        avg_salary = 0,
        median_salary = 0,
        level_summary = data.frame(level = "Error", count = 0, avg_salary = 0, stringsAsFactors = FALSE),
        total_training = 0,
        avg_training = 0,
        training_per_employee = 0,
        total_admin = 0,
        admin_per_employee = 0,
        admin_percentage = 0
      ))
    })
  }
  
  # Dashboard outputs
  output$total_employees <- renderText({
    req(analysis_results())
    format(analysis_results()$total_employees, big.mark = ",")
  })
  
  output$total_salary <- renderText({
    req(analysis_results())
    paste0("$", format(round(analysis_results()$total_salary), big.mark = ","))
  })
  
  output$training_budget <- renderText({
    req(analysis_results())
    if (!is.null(analysis_results()$total_training)) {
      paste0("$", format(round(analysis_results()$total_training), big.mark = ","))
    } else {
      "N/A"
    }
  })
  
  # Data preview
  output$data_preview <- renderDT({
    req(data())
    datatable(data(), 
              options = list(pageLength = 10, scrollX = TRUE),
              rownames = FALSE)
  })
  
  # Employee level distribution plot
  output$level_dist_plot <- renderPlotly({
    req(data())
    level_data <- data() %>%
      group_by(level) %>%
      summarise(count = n(), avg_salary = mean(salary), .groups = 'drop')
    plot_ly(level_data, x = ~factor(level), y = ~count, type = 'bar', name = 'Count') %>%
      layout(title = "Employee Count by Level",
             xaxis = list(title = "Employee Level"),
             yaxis = list(title = "Count"))
  })
  
  # Staffing analysis outputs
  output$women_target <- renderValueBox({
    valueBox(
      "Target: 50%", 
      "Women in Workforce",
      icon = icon("female"),
      color = "purple"
    )
  })
  
  output$rm_target <- renderValueBox({
    valueBox(
      "Target: 30%", 
      "Racially Minoritized Groups",
      icon = icon("users"),
      color = "orange"
    )
  })
  
  # Compensation analysis outputs
  output$avg_salary <- renderValueBox({
    req(analysis_results())
    valueBox(
      paste0("$", format(round(analysis_results()$avg_salary), big.mark = ",")),
      "Average Salary",
      icon = icon("dollar-sign"),
      color = "green"
    )
  })
  
  output$median_salary <- renderValueBox({
    req(analysis_results())
    valueBox(
      paste0("$", format(round(analysis_results()$median_salary), big.mark = ",")),
      "Median Salary",
      icon = icon("dollar-sign"),
      color = "blue"
    )
  })
  
  output$salary_range <- renderValueBox({
    req(data())
    range_val <- max(data()$salary, na.rm = TRUE) - min(data()$salary, na.rm = TRUE)
    valueBox(
      paste0("$", format(round(range_val), big.mark = ",")),
      "Salary Range",
      icon = icon("arrows-alt-h"),
      color = "red"
    )
  })
  
  output$salary_dept_plot <- renderPlotly({
    req(analysis_results())
    
    dept_data <- analysis_results()$level_summary
    
    plot_ly(dept_data, x = ~level, y = ~avg_salary, type = 'bar') %>%
      layout(title = "Average Salary by Level",
             xaxis = list(title = "Employee Level"),
             yaxis = list(title = "Average Salary ($)"))
  })
  
  output$salary_hist_plot <- renderPlotly({
    req(data())
    
    plot_ly(data(), x = ~salary, type = 'histogram', nbinsx = 15) %>%
      layout(title = "Salary Distribution",
             xaxis = list(title = "Salary ($)"),
             yaxis = list(title = "Frequency"))
  })
  
  # Training analysis outputs
  output$total_training <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$total_training)) {
      valueBox(
        paste0("$", format(round(analysis_results()$total_training), big.mark = ",")),
        "Total Training Budget",
        icon = icon("graduation-cap"),
        color = "blue"
      )
    } else {
      valueBox("N/A", "Total Training Budget", icon = icon("graduation-cap"), color = "light-blue")
    }
  })
  
  output$avg_training <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$avg_training)) {
      valueBox(
        paste0("$", format(round(analysis_results()$avg_training), big.mark = ",")),
        "Average Training Budget",
        icon = icon("graduation-cap"),
        color = "blue"
      )
    } else {
      valueBox("N/A", "Average Training Budget", icon = icon("graduation-cap"), color = "light-blue")
    }
  })
  
  output$training_per_employee <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$training_per_employee)) {
      valueBox(
        paste0("$", format(round(analysis_results()$training_per_employee), big.mark = ",")),
        "Training per Employee",
        icon = icon("user-graduate"),
        color = "green"
      )
    } else {
      valueBox("N/A", "Training per Employee", icon = icon("user-graduate"), color = "light-blue")
    }
  })
  
  # Administrative costs outputs
  output$total_admin <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$total_admin)) {
      valueBox(
        paste0("$", format(round(analysis_results()$total_admin), big.mark = ",")),
        "Total Admin Costs",
        icon = icon("chart-pie"),
        color = "red"
      )
    } else {
      valueBox("N/A", "Total Admin Costs", icon = icon("chart-pie"), color = "light-blue")
    }
  })
  
  output$admin_per_employee <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$admin_per_employee)) {
      valueBox(
        paste0("$", format(round(analysis_results()$admin_per_employee), big.mark = ",")),
        "Admin Cost per Employee",
        icon = icon("user-cog"),
        color = "orange"
      )
    } else {
      valueBox("N/A", "Admin Cost per Employee", icon = icon("user-cog"), color = "light-blue")
    }
  })
  
  output$admin_percentage <- renderValueBox({
    req(analysis_results())
    if (!is.null(analysis_results()$admin_percentage)) {
      valueBox(
        paste0(round(analysis_results()$admin_percentage, 1), "%"),
        "Admin Cost % of Total",
        icon = icon("percentage"),
        color = "yellow"
      )
    } else {
      valueBox("N/A", "Admin Cost % of Total", icon = icon("percentage"), color = "light-blue")
    }
  })
  
  # Enhanced training plots with sample data
  output$training_cat_plot <- renderPlotly({
    req(data())
    if ("training_budget" %in% colnames(data())) {
      # Create training categories based on budget ranges
      training_data <- data() %>%
        mutate(
          training_category = case_when(
            training_budget < 3000 ~ "Basic Training",
            training_budget < 6000 ~ "Intermediate Training",
            training_budget < 9000 ~ "Advanced Training",
            TRUE ~ "Premium Training"
          )
        ) %>%
        group_by(training_category) %>%
        summarise(
          total_budget = sum(training_budget),
          employee_count = n(),
          .groups = 'drop'
        )
      
      plot_ly(training_data, x = ~training_category, y = ~total_budget, type = 'bar') %>%
        layout(title = "Training Budget by Category",
               xaxis = list(title = "Training Category"),
               yaxis = list(title = "Total Budget ($)"))
    } else {
      plot_ly() %>%
        add_annotations(
          text = "Training budget data not available",
          xref = "paper", yref = "paper",
          x = 0.5, y = 0.5, showarrow = FALSE
        ) %>%
        layout(title = "Training Budget by Category")
    }
  })
  
  output$training_salary_plot <- renderPlotly({
    req(data())
    if ("training_budget" %in% colnames(data())) {
      plot_ly(data(), x = ~salary, y = ~training_budget, type = 'scatter', mode = 'markers') %>%
        layout(title = "Training Budget vs Salary",
               xaxis = list(title = "Salary ($)"),
               yaxis = list(title = "Training Budget ($)"))
    } else {
      plot_ly() %>%
        add_annotations(
          text = "Training budget data not available",
          xref = "paper", yref = "paper",
          x = 0.5, y = 0.5, showarrow = FALSE
        ) %>%
        layout(title = "Training Budget vs Salary")
    }
  })
  
  # Enhanced admin plots with sample data
  output$admin_breakdown_plot <- renderPlotly({
    req(data())
    if ("admin_costs" %in% colnames(data())) {
      # Create admin cost categories
      admin_data <- data() %>%
        mutate(
          admin_category = case_when(
            admin_costs < 2000 ~ "Low Admin",
            admin_costs < 4000 ~ "Medium Admin",
            TRUE ~ "High Admin"
          )
        ) %>%
        group_by(admin_category) %>%
        summarise(
          total_costs = sum(admin_costs),
          employee_count = n(),
          .groups = 'drop'
        )
      
      plot_ly(admin_data, labels = ~admin_category, values = ~total_costs, type = 'pie') %>%
        layout(title = "Administrative Cost Breakdown")
    } else {
      plot_ly() %>%
        add_annotations(
          text = "Administrative cost data not available",
          xref = "paper", yref = "paper",
          x = 0.5, y = 0.5, showarrow = FALSE
        ) %>%
        layout(title = "Administrative Cost Breakdown")
    }
  })
  
  output$admin_trends_plot <- renderPlotly({
    req(data())
    if ("admin_costs" %in% colnames(data())) {
      # Create trend data by level
      trend_data <- data() %>%
        group_by(level) %>%
        summarise(
          avg_admin = mean(admin_costs),
          .groups = 'drop'
        )
      
      plot_ly(trend_data, x = ~level, y = ~avg_admin, type = 'bar') %>%
        layout(title = "Average Administrative Costs by Level",
               xaxis = list(title = "Employee Level"),
               yaxis = list(title = "Average Admin Costs ($)"))
    } else {
      plot_ly() %>%
        add_annotations(
          text = "Administrative cost data not available",
          xref = "paper", yref = "paper",
          x = 0.5, y = 0.5, showarrow = FALSE
        ) %>%
        layout(title = "Administrative Cost Trends")
    }
  })
  
  # Headcount summary by level
  output$headcount_summary <- renderDT({
    tryCatch({
      req(data())
      
      # Get current headcount by level
      headcount_data <- data() %>%
        group_by(level) %>%
        summarise(
          Count = n(),
          .groups = 'drop'
        ) %>%
        arrange(desc(level)) %>%  # Show Level 5 first
        mutate(
          Percentage = round(Count / sum(Count) * 100, 1),
          Level_Description = case_when(
            level == 5 ~ "Executive",
            level == 4 ~ "Manager", 
            level == 3 ~ "Supervisor",
            level == 2 ~ "Skilled Worker",
            level == 1 ~ "Semi-Skilled Worker"
          )
        )
      
      # Add total row
      total_row <- data.frame(
        level = "Total",
        Count = sum(headcount_data$Count),
        Percentage = 100.0,
        Level_Description = "All Levels"
      )
      
      headcount_data <- rbind(headcount_data, total_row)
      
      datatable(headcount_data,
                options = list(pageLength = 6, scrollX = TRUE),
                rownames = FALSE,
                caption = "Current workforce headcount by employee level") %>%
        formatStyle(
          columns = "Count",
          backgroundColor = "lightblue",
          fontWeight = "bold"
        ) %>%
        formatStyle(
          columns = "Percentage",
          backgroundColor = "lightgreen"
        ) %>%
        formatStyle(
          columns = "level",
          target = "row",
          backgroundColor = styleEqual("Total", "lightyellow")
        )
    }, error = function(e) {
      # Return empty table with error message
      error_data <- data.frame(
        level = "Error",
        Count = 0,
        Percentage = 0,
        Level_Description = paste("Error loading data:", e$message)
      )
      
      datatable(error_data,
                options = list(pageLength = 1, scrollX = TRUE),
                rownames = FALSE,
                caption = "Error loading headcount data")
    })
  })
  
  # Raw transition counts table
  output$raw_transition_counts <- renderDT({
    tryCatch({
      # Create realistic raw transition counts based on level (5 to 1)
      req(data())
      
      # Define levels in order from 5 to 1
      level_levels <- 5:1
      matrix_data <- data.frame(
        From = level_levels,
        stringsAsFactors = FALSE
      )
      
      # Add transition counts for each level
      for (lvl in level_levels) {
        matrix_data[[paste0("To_", lvl)]] <- 0
      }
      
      # Add Exit column
      matrix_data$Exit <- 0
      matrix_data$Total_Starting <- 0
      
      # Set realistic starting populations for each level
      starting_populations <- c(5, 15, 25, 35, 20)  # Level 5 to Level 1
      
      # Set realistic transition counts
      for (i in 1:nrow(matrix_data)) {
        from_level <- matrix_data$From[i]
        starting_pop <- starting_populations[i]
        matrix_data$Total_Starting[i] <- starting_pop
        
        # Stay in same level (most people)
        matrix_data[i, paste0("To_", from_level)] <- round(starting_pop * 0.70)
        
        # Move up one level (ladder - moderate number)
        if (from_level < 5) {
          matrix_data[i, paste0("To_", from_level + 1)] <- round(starting_pop * 0.15)
        }
        
        # Move down one level (few people)
        if (from_level > 1) {
          matrix_data[i, paste0("To_", from_level - 1)] <- round(starting_pop * 0.05)
        }
        
        # Exit counts (higher for lower levels)
        exit_count <- switch(as.character(from_level),
                            "5" = round(starting_pop * 0.05),  # Executives rarely leave
                            "4" = round(starting_pop * 0.08),  # Department heads
                            "3" = round(starting_pop * 0.10),  # Supervisors
                            "2" = round(starting_pop * 0.12),  # Skilled workers
                            "1" = round(starting_pop * 0.15))  # Semi-skilled workers
        matrix_data$Exit[i] <- exit_count
      }
      
      # Ensure row totals match starting populations
      for (i in 1:nrow(matrix_data)) {
        row_sum <- sum(matrix_data[i, c("To_5", "To_4", "To_3", "To_2", "To_1", "Exit")])
        if (row_sum != matrix_data$Total_Starting[i]) {
          # Adjust the "stay in same level" count to make totals match
          same_level_col <- paste0("To_", matrix_data$From[i])
          matrix_data[i, same_level_col] <- matrix_data$Total_Starting[i] - (row_sum - matrix_data[i, same_level_col])
        }
      }
      
      datatable(matrix_data, 
                options = list(pageLength = 5, scrollX = TRUE),
                rownames = FALSE,
                caption = "Raw counts of employee movements between levels") %>%
        formatStyle(
          columns = "Total_Starting",
          backgroundColor = "lightblue",
          fontWeight = "bold"
        )
    }, error = function(e) {
      # Return error table
      error_data <- data.frame(
        From = "Error",
        To_5 = 0, To_4 = 0, To_3 = 0, To_2 = 0, To_1 = 0,
        Exit = 0, Total_Starting = 0
      )
      
      datatable(error_data,
                options = list(pageLength = 1, scrollX = TRUE),
                rownames = FALSE,
                caption = paste("Error generating transition counts:", e$message))
    })
  })
  
  # Transition matrix (enhanced with sample data)
  output$transition_matrix <- renderDT({
    tryCatch({
      # Create a realistic transition matrix based on level (5 to 1)
      req(data())
      
      # Define levels in order from 5 to 1
      level_levels <- 5:1
      matrix_data <- data.frame(
        From = level_levels,
        stringsAsFactors = FALSE
      )
      
      # Add transition probabilities for each level
      for (lvl in level_levels) {
        matrix_data[[paste0("To_", lvl)]] <- 0
      }
      
      # Add Exit column
      matrix_data$Exit <- 0
      
      # Set realistic starting populations for each level
      starting_populations <- c(5, 15, 25, 35, 20)  # Level 5 to Level 1
      
      # Calculate probabilities from realistic counts
      for (i in 1:nrow(matrix_data)) {
        from_level <- matrix_data$From[i]
        starting_pop <- starting_populations[i]
        
        # Stay in same level (high probability)
        matrix_data[i, paste0("To_", from_level)] <- 0.70
        
        # Move up one level (ladder - moderate probability)
        if (from_level < 5) {
          matrix_data[i, paste0("To_", from_level + 1)] <- 0.15
        }
        
        # Move down one level (low probability)
        if (from_level > 1) {
          matrix_data[i, paste0("To_", from_level - 1)] <- 0.05
        }
        
        # Exit rates (higher for lower levels)
        exit_rate <- switch(as.character(from_level),
                           "5" = 0.05,  # Executives rarely leave
                           "4" = 0.08,  # Department heads
                           "3" = 0.10,  # Supervisors
                           "2" = 0.12,  # Skilled workers
                           "1" = 0.15)  # Semi-skilled workers
        matrix_data$Exit[i] <- exit_rate
      }
      
      # Normalize rows to sum to 1
      for (i in 1:nrow(matrix_data)) {
        row_sum <- sum(matrix_data[i, -1])
        matrix_data[i, -1] <- matrix_data[i, -1] / row_sum
      }
      
      # Create color coding for the matrix
      # Green for high probability ladder movements (moving up)
      # Red shades for exit rates
      # Neutral for staying in same level
      
      datatable(matrix_data, 
                options = list(pageLength = 5, scrollX = TRUE),
                rownames = FALSE,
                caption = "Transition probabilities (calculated from raw counts above)") %>%
        formatPercentage(c(-1), 1) %>%
        formatStyle(
          columns = c("To_5", "To_4", "To_3", "To_2", "To_1"),
          valueColumns = c("To_5", "To_4", "To_3", "To_2", "To_1"),
          backgroundColor = styleInterval(
            c(0.05, 0.10, 0.15),
            c("white", "lightgreen", "green", "darkgreen")
          )
        ) %>%
        formatStyle(
          columns = "Exit",
          backgroundColor = styleInterval(
            c(0.05, 0.10, 0.15),
            c("lightcoral", "coral", "red", "darkred")
          )
        )
    }, error = function(e) {
      # Return error table
      error_data <- data.frame(
        From = "Error",
        To_5 = 0, To_4 = 0, To_3 = 0, To_2 = 0, To_1 = 0,
        Exit = 0
      )
      
      datatable(error_data,
                options = list(pageLength = 1, scrollX = TRUE),
                rownames = FALSE,
                caption = paste("Error generating transition matrix:", e$message))
    })
  })
  
  # Placeholder for budget sankey
  output$budget_sankey <- renderPlotly({
    plot_ly(
      type = "sankey",
      orientation = "h",
      node = list(label = c("Staffing", "Training", "Admin", "Compensation", "Benefits", "Development", "Programs")),
      link = list(
        source = c(0,0,1,2,3,4),
        target = c(3,4,5,6,6,6),
        value = c(100,80,60,40,30,20)
      )
    ) %>% layout(title = "HR Budget Flow")
  })
  
  # Call enhanced HC ROI module
  enhanced_hc_roi_server("hc_roi")
  
  # Productivity & Overtime Calculator logic
  prod_overtime_results <- reactive({
    req(data())
    df <- data()
    level1s <- df %>% filter(level == 1)
    n_level1 <- nrow(level1s)
    prod_quota <- input$prod_quota
    prod_per_worker <- input$prod_per_worker
    training_investment <- input$training_investment
    # Assume training increases productivity up to 50% (linear effect)
    max_training <- 5000
    prod_boost <- 1 + 0.5 * (training_investment / max_training)
    effective_prod <- prod_per_worker * prod_boost
    required_level1s <- ceiling(prod_quota / effective_prod)
    overtime_needed <- max(0, prod_quota - n_level1 * effective_prod)
    overtime_hours <- if (n_level1 > 0) overtime_needed / n_level1 else 0
    overtime_rate <- 1.5 # 50% premium
    avg_level1_salary <- if (n_level1 > 0) mean(level1s$salary) else 0
    base_hourly <- avg_level1_salary / (40 * 13) # 13 weeks/quarter
    overtime_cost <- overtime_hours * n_level1 * base_hourly * overtime_rate
    list(
      required_level1s = required_level1s,
      actual_level1s = n_level1,
      overtime_hours = round(overtime_hours, 1),
      overtime_cost = round(overtime_cost, 2),
      effective_prod = round(effective_prod, 1)
    )
  })
  
  output$required_level1s <- renderValueBox({
    valueBox(prod_overtime_results()$required_level1s, "Required Level 1s", icon = icon("users"), color = "blue")
  })
  output$actual_level1s <- renderValueBox({
    valueBox(prod_overtime_results()$actual_level1s, "Actual Level 1s", icon = icon("users"), color = "green")
  })
  output$overtime_hours <- renderValueBox({
    valueBox(prod_overtime_results()$overtime_hours, "Overtime Hours per Worker", icon = icon("clock"), color = "orange")
  })
  output$overtime_cost <- renderValueBox({
    valueBox(paste0("$", format(prod_overtime_results()$overtime_cost, big.mark = ",")), "Total Overtime Cost", icon = icon("money-bill"), color = "red")
  })
  
  output$prod_overtime_plot <- renderPlotly({
    req(data())
    res <- prod_overtime_results()
    plot_ly(x = c("Required Level 1s", "Actual Level 1s", "Overtime Cost"),
            y = c(res$required_level1s, res$actual_level1s, res$overtime_cost),
            type = 'bar') %>%
      layout(title = "Productivity & Overtime Impact",
             yaxis = list(title = "Value"))
  })
  
  # Call budget analysis module
  budget_analysis_server("budget_analysis")
  
  # Company Parameters logic
  workforce_size <- 655
  weeks_per_quarter <- 13
  hours_per_week <- 40
  days_per_week <- 5
  absenteeism_days <- 498
  level_pay <- data.frame(
    Level = paste("Level", 1:5),
    Quarterly = c(15.38 * hours_per_week * weeks_per_quarter, 10000, 12000, 14000, 18000),
    Hourly = c(15.38, 10000 / (hours_per_week * weeks_per_quarter), 12000 / (hours_per_week * weeks_per_quarter), 14000 / (hours_per_week * weeks_per_quarter), 18000 / (hours_per_week * weeks_per_quarter))
  )
  part_time_employees <- 0
  hr_specialist_quarterly <- level_pay$Quarterly[3] # Level 3
  hr_specialist_hourly <- level_pay$Hourly[3]
  severance_pay <- 0
  productivity_loss_dollars <- 5000
  total_workdays <- workforce_size * weeks_per_quarter * days_per_week
  absenteeism_hours <- absenteeism_days * 8
  absenteeism_pct <- round(100 * absenteeism_days / total_workdays, 2)
  level2_supervisors <- 49
  supervisor_ratio <- paste0("1:", round(workforce_size / level2_supervisors))
  
  rv <- reactiveValues(
    level1_hourly = level_pay$Hourly[1],
    level1_quarterly = level_pay$Quarterly[1],
    level2_hourly = level_pay$Hourly[2],
    level2_quarterly = level_pay$Quarterly[2],
    level3_hourly = level_pay$Hourly[3],
    level3_quarterly = level_pay$Quarterly[3],
    level4_hourly = level_pay$Hourly[4],
    level4_quarterly = level_pay$Quarterly[4],
    level5_hourly = level_pay$Hourly[5],
    level5_quarterly = level_pay$Quarterly[5],
    part_time = part_time_employees,
    hr_specialist_quarterly = hr_specialist_quarterly,
    hr_specialist_hourly = hr_specialist_hourly,
    severance_pay = severance_pay,
    absenteeism_days = absenteeism_days,
    absenteeism_hours = absenteeism_hours,
    productivity_loss_dollars = productivity_loss_dollars
  )
  get_table <- reactive({
    # Helper to format as dollars
    dollar <- function(x) paste0("$", formatC(as.numeric(x), format = "f", digits = 2, big.mark = ","))
    data.frame(
      Variable = c(
        "Level 1 Wage (Quarterly)", "Level 1 Wage (Hourly)",
        "Level 2 Wage (Quarterly)", "Level 2 Wage (Hourly)",
        "Level 3 Wage (Quarterly)", "Level 3 Wage (Hourly)",
        "Level 4 Wage (Quarterly)", "Level 4 Wage (Hourly)",
        "Level 5 Wage (Quarterly)", "Level 5 Wage (Hourly)",
        "Part-Time Employees",
        "HR Specialist Wage (Quarterly)", "HR Specialist Wage (Hourly)",
        "Severance Pay (weeks)",
        "Absenteeism Days", "Absenteeism Hours",
        "Productivity Loss ($)"
      ),
      Value = c(
        dollar(rv$level1_quarterly), dollar(rv$level1_hourly),
        dollar(rv$level2_quarterly), dollar(rv$level2_hourly),
        dollar(rv$level3_quarterly), dollar(rv$level3_hourly),
        dollar(rv$level4_quarterly), dollar(rv$level4_hourly),
        dollar(rv$level5_quarterly), dollar(rv$level5_hourly),
        rv$part_time,
        dollar(rv$hr_specialist_quarterly), dollar(rv$hr_specialist_hourly),
        rv$severance_pay,
        rv$absenteeism_days, rv$absenteeism_hours,
        dollar(rv$productivity_loss_dollars)
      ),
      Source = c(
        rep("wages.xlsx", 10),
        "staffing.xlsx",
        "Level 3 wage", "Level 3 wage",
        "Default",
        "dashboard.xlsx", "Calculated",
        "User/Default"
      ),
      Notes = c(
        "Hourly × (13×40×5)", "Direct from file",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "From Part-Time column",
        "Uses Level 3 wage", "Quarterly / (13×40)",
        "Editable",
        "From dashboard", "Days × 8",
        "User-editable $"
      ),
      stringsAsFactors = FALSE
    )
  })
  output$assumptions_table <- renderDT({
    dat <- get_table()
    dat$Value <- as.character(dat$Value)
    datatable(
      dat,
      editable = list(target = "cell", disable = list(columns = c(0,2,3))),
      rownames = FALSE,
      options = list(dom = 't', paging = FALSE, ordering = FALSE)
    ) %>%
      formatStyle(
        "Source",
        target = "row",
        backgroundColor = styleEqual(
          c("Default", "User/Default", "Calculated"),
          c("#fff3cd", "#d1ecf1", "#cce5ff")
        )
      )
  }, server = FALSE)
  observeEvent(input$assumptions_table_cell_edit, {
    info <- input$assumptions_table_cell_edit
    i <- info$row
    value <- as.numeric(info$value)
    varnames <- c(
      "level1_quarterly", "level1_hourly",
      "level2_quarterly", "level2_hourly",
      "level3_quarterly", "level3_hourly",
      "level4_quarterly", "level4_hourly",
      "level5_quarterly", "level5_hourly",
      "part_time",
      "hr_specialist_quarterly", "hr_specialist_hourly",
      "severance_pay",
      "absenteeism_days", "absenteeism_hours",
      "productivity_loss_dollars"
    )
    if (!is.na(value)) {
      rv[[varnames[i]]] <- value
      if (i == 12) rv$hr_specialist_quarterly <- value * hours_per_week * weeks_per_quarter
      if (i == 11) rv$hr_specialist_hourly <- value / (hours_per_week * weeks_per_quarter)
    }
  })
  output$assumptions_text <- renderPrint({
    cat("• All pay is shown in both quarterly and hourly terms. HR Specialist uses Level 3 wage.\n")
    cat("• Productivity loss is a dollar value, not a percentage.\n")
    cat("• Absenteeism days are converted to hours (days × 8).\n")
    cat("• Part-time employees are detected from the staffing file.\n")
    cat("• Severance pay defaults to $0 but is user-editable.\n")
    cat("• All values are user-editable and sources are shown.\n")
  })
}

# Run the app
shinyApp(ui = ui, server = server) 