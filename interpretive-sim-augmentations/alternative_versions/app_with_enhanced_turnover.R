# Enhanced HR Analytics Dashboard with Complete Turnover Costing
# This app includes every feature from the turnover costing teaching materials

library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)
library(readxl)
library(tidyr)
library(rmarkdown)

# Source modules
source("modules/hc_roi/enhanced_hc_roi_module.R")
source("modules/hc_roi/enhanced_turnover_module.R")
source("modules/hris_simulator/hris_simulator_module.R")
source("modules/budget_analysis/budget_analysis_module.R")
source("modules/financial_statements/financial_statements_module.R")
source("utils/common_functions.R")

# UI Component
ui <- dashboardPage(
  dashboardHeader(title = "Enhanced HR Analytics Dashboard"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Enhanced Turnover Costing", tabName = "enhanced_turnover", icon = icon("calculator")),
      menuItem("Human Capital ROI", tabName = "hc_roi", icon = icon("chart-line")),
      menuItem("HRIS Simulator", tabName = "hris_sim", icon = icon("database")),
      menuItem("Budget Analysis", tabName = "budget", icon = icon("chart-pie")),
      menuItem("Financial Statements", tabName = "financial", icon = icon("file-invoice-dollar")),
      menuItem("Data Upload", tabName = "data_upload", icon = icon("upload")),
      menuItem("Legacy Features", tabName = "legacy", icon = icon("archive"))
    )
  ),
  dashboardBody(
    tabItems(
      # Overview Tab
      tabItem(tabName = "overview",
              fluidRow(
                box(
                  title = "Enhanced HR Analytics Dashboard",
                  "This dashboard provides comprehensive HR analytics tools with complete turnover costing functionality that matches every feature from your teaching materials.",
                  width = 12
                )
              ),
              fluidRow(
                box(
                  title = "Student Information",
                  textInput("user_name", "Student Name:", value = "Boudreaux Thibodaux", placeholder = "Enter your name"),
                  p("Your name will be included in all exported reports for assignment verification."),
                  width = 6
                ),
                box(
                  title = "Enhanced Turnover Costing Features",
                  "✅ All 4 cost categories (Separation, Replacement, Training, Productivity)\n
                   ✅ Detailed breakdown of each cost component\n
                   ✅ Real-time parameter sensitivity analysis\n
                   ✅ Cost optimization insights and recommendations\n
                   ✅ Educational explanations for each calculation\n
                   ✅ Professional visualizations and reporting",
                  width = 6
                )
              ),
              fluidRow(
                box(
                  title = "Teaching Materials Alignment",
                  "✅ Complete implementation of Costing Turnover.xlsx methodology\n
                   ✅ All calculation steps from Turnover Cost Calculation.pptx\n
                   ✅ Interactive parameter testing capabilities\n
                   ✅ Educational context and explanations\n
                   ✅ Export and reporting functionality",
                  width = 12
                )
              )
      ),
      
      # Enhanced Turnover Costing Tab
      tabItem(tabName = "enhanced_turnover",
              enhanced_turnover_ui("enhanced_turnover")
      ),
      
      # Human Capital ROI Tab
      tabItem(tabName = "hc_roi",
              enhanced_hc_roi_ui("hc_roi", user_name = "Student Analysis")
      ),
      
      # HRIS Simulator Tab
      tabItem(tabName = "hris_sim",
              hris_simulator_ui("hris_sim")
      ),
      
      # Budget Analysis Tab
      tabItem(tabName = "budget",
              budget_analysis_ui("budget")
      ),
      
      # Financial Statements Tab
      tabItem(tabName = "financial",
              financial_statements_ui("financial")
      ),
      
      # Data Upload Tab
      tabItem(tabName = "data_upload",
              fluidRow(
                box(
                  title = "Upload Data Files",
                  fileInput("upload_file", "Choose Excel/CSV file",
                           accept = c(".xlsx", ".xls", ".csv")),
                  actionButton("process_upload", "Process File", class = "btn-primary"),
                  width = 6
                ),
                box(
                  title = "Upload Status",
                  verbatimTextOutput("upload_status"),
                  width = 6
                )
              ),
              fluidRow(
                box(
                  title = "Data Preview",
                  DTOutput("upload_preview"),
                  width = 12
                )
              )
      ),
      
      # Legacy Features Tab
      tabItem(tabName = "legacy",
              fluidRow(
                box(
                  title = "Legacy Features",
                  "This section will contain legacy features from the original app. 
                  Features will be migrated here as needed.",
                  width = 12
                )
              )
      )
    )
  )
)

# Server Component
server <- function(input, output, session) {
  
  # Get user name with default
  user_name <- reactive({
    if (is.null(input$user_name) || input$user_name == "") {
      "Boudreaux Thibodaux"
    } else {
      input$user_name
    }
  })
  
  # Initialize modules
  enhanced_turnover_results <- enhanced_turnover_server("enhanced_turnover")
  hc_roi_results <- enhanced_hc_roi_server("hc_roi", user_name = user_name)
  hris_sim_results <- hris_simulator_server("hris_sim")
  budget_results <- budget_analysis_server("budget")
  financial_results <- financial_statements_server("financial")
  
  # Data upload functionality
  uploaded_data <- reactiveVal(NULL)
  
  observeEvent(input$process_upload, {
    req(input$upload_file)
    
    tryCatch({
      file_path <- input$upload_file$datapath
      file_ext <- tools::file_ext(input$upload_file$name)
      
      if (file_ext %in% c("xlsx", "xls")) {
        data <- read_excel(file_path)
      } else if (file_ext == "csv") {
        data <- read.csv(file_path)
      } else {
        stop("Unsupported file format")
      }
      
      uploaded_data(data)
      output$upload_status <- renderText("File uploaded successfully!")
      
    }, error = function(e) {
      output$upload_status <- renderText(paste("Error:", e$message))
    })
  })
  
  output$upload_preview <- renderDT({
    req(uploaded_data())
    datatable(uploaded_data(), options = list(pageLength = 10, scrollX = TRUE))
  })
  
  # PDF Export Handlers for HC ROI Module
  
  # Turnover PDF Export
  output$export_turnover_pdf <- downloadHandler(
    filename = function() {
      paste0("Turnover_Cost_Analysis_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      # Get turnover data
      turnover_data <- hc_roi_results$turnover_costs()
      
      if (is.null(turnover_data)) {
        # Create placeholder content if no data
        rmd_content <- paste0('
---
title: "Turnover Cost Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Turnover Cost Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of employee turnover costs using established methodologies from leading HR research.

## Instructions

Please run the turnover cost calculation in the app to generate detailed analysis results.

## Methodology

This analysis follows the comprehensive turnover costing methodology developed by Cascio, Boudreau, and Fink (2019), which includes:

### Four Main Cost Categories:

1. **Separation Costs**
   - Exit interview time and costs
   - Administrative processing
   - Separation pay and benefits
   - Unemployment tax implications

2. **Replacement Costs**
   - Job posting and recruitment
   - Pre-employment administration
   - Interview and selection processes
   - Testing and assessment
   - Staff meetings and coordination
   - Travel and relocation expenses
   - Post-employment information processing
   - Medical examinations

3. **Training Costs**
   - Orientation programs
   - Formal training sessions
   - On-the-job training
   - Supervisor time and resources

4. **Performance Difference**
   - Lost productivity during transition
   - Performance gap between departing and new employees

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      } else {
        # Create detailed content with actual data
        rmd_content <- paste0('
---
title: "Turnover Cost Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Turnover Cost Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of employee turnover costs using established methodologies from leading HR research.

## Key Findings

- **Total Turnover Cost:** $', format(round(turnover_data$total_cost), big.mark = ",", scientific = FALSE), '
- **Cost per Employee:** $', format(round(turnover_data$cost_per_employee, 2), big.mark = ",", scientific = FALSE), '
- **Separation Costs:** $', format(round(turnover_data$total_separation_costs), big.mark = ",", scientific = FALSE), '
- **Replacement Costs:** $', format(round(turnover_data$total_replacement_costs), big.mark = ",", scientific = FALSE), '
- **Training Costs:** $', format(round(turnover_data$total_training_costs), big.mark = ",", scientific = FALSE), '
- **Performance Difference:** $', format(round(turnover_data$performance_difference), big.mark = ",", scientific = FALSE), '

## Detailed Cost Breakdown

### Separation Costs
- **Exit Interview:** $', format(round(turnover_data$s1_exit_interview), big.mark = ",", scientific = FALSE), '
- **Administrative Functions:** $', format(round(turnover_data$s2_admin_functions), big.mark = ",", scientific = FALSE), '
- **Separation Pay:** $', format(round(turnover_data$s3_separation_pay), big.mark = ",", scientific = FALSE), '
- **Unemployment Tax:** $', format(round(turnover_data$s4_unemployment_tax), big.mark = ",", scientific = FALSE), '

### Replacement Costs
- **Job Availability:** $', format(round(turnover_data$r1_job_availability), big.mark = ",", scientific = FALSE), '
- **Pre-Employment Admin:** $', format(round(turnover_data$r2_pre_employment_admin), big.mark = ",", scientific = FALSE), '
- **Entrance Interview:** $', format(round(turnover_data$r3_entrance_interview), big.mark = ",", scientific = FALSE), '
- **Testing:** $', format(round(turnover_data$r4_testing), big.mark = ",", scientific = FALSE), '
- **Staff Meeting:** $', format(round(turnover_data$r5_staff_meeting), big.mark = ",", scientific = FALSE), '
- **Travel/Moving:** $', format(round(turnover_data$r6_travel_moving), big.mark = ",", scientific = FALSE), '
- **Post-Employment Info:** $', format(round(turnover_data$r7_post_employment), big.mark = ",", scientific = FALSE), '
- **Medical Exams:** $', format(round(turnover_data$r8_medical_exams), big.mark = ",", scientific = FALSE), '

### Training Costs
- **Orientation:** $', format(round(turnover_data$t1_orientation), big.mark = ",", scientific = FALSE), '
- **Formal Training:** $', format(round(turnover_data$t2_formal_training), big.mark = ",", scientific = FALSE), '
- **On-the-Job Training:** $', format(round(turnover_data$t3_ojt), big.mark = ",", scientific = FALSE), '

## Methodology

This analysis follows the comprehensive turnover costing methodology developed by Cascio, Boudreau, and Fink (2019), which includes:

### Four Main Cost Categories:

1. **Separation Costs**
   - Exit interview time and costs
   - Administrative processing
   - Separation pay and benefits
   - Unemployment tax implications

2. **Replacement Costs**
   - Job posting and recruitment
   - Pre-employment administration
   - Interview and selection processes
   - Testing and assessment
   - Staff meetings and coordination
   - Travel and relocation expenses
   - Post-employment information processing
   - Medical examinations

3. **Training Costs**
   - Orientation programs
   - Formal training sessions
   - On-the-job training
   - Supervisor time and resources

4. **Performance Difference**
   - Lost productivity during transition
   - Performance gap between departing and new employees

## Strategic Recommendations

Based on the analysis, consider the following strategies to reduce turnover costs:

1. **Improve Retention Programs**
   - Enhance employee engagement initiatives
   - Implement career development programs
   - Strengthen compensation and benefits packages

2. **Optimize Recruitment Processes**
   - Streamline hiring procedures
   - Improve candidate selection methods
   - Reduce time-to-fill positions

3. **Enhance Training Programs**
   - Develop comprehensive onboarding
   - Implement ongoing skill development
   - Create mentorship programs

4. **Monitor Performance Metrics**
   - Track turnover rates by department
   - Analyze reasons for separation
   - Measure training effectiveness

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      }
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # Absenteeism PDF Export
  output$export_absenteeism_pdf <- downloadHandler(
    filename = function() {
      paste0("Absenteeism_Cost_Analysis_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      # Get absenteeism data
      absenteeism_data <- hc_roi_results$absenteeism_costs()
      
      if (is.null(absenteeism_data)) {
        # Create placeholder content if no data
        rmd_content <- paste0('
---
title: "Absenteeism Cost Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Absenteeism Cost Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of employee absenteeism costs using the 12-step methodology from leading HR research.

## Instructions

Please run the absenteeism cost calculation in the app to generate detailed analysis results.

## Methodology

This analysis follows the 12-step absenteeism costing methodology developed by Cascio, Boudreau, and Fink (2019):

### 12-Step Process:

1. **Calculate Total Scheduled Hours**
2. **Calculate Absenteeism Rate**
3. **Calculate Average Annual Salary**
4. **Calculate Benefits per Year**
5. **Calculate Benefits per Week**
6. **Calculate Benefits per Hour**
7. **Calculate Total Compensation per Hour**
8. **Calculate Total Compensation Lost**
9. **Calculate Supervisor Hours Lost**
10. **Calculate Supervisor Total Compensation**
11. **Calculate Total Supervisor Salary Lost**
12. **Calculate Total Absenteeism Costs**

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      } else {
        # Create detailed content with actual data
        rmd_content <- paste0('
---
title: "Absenteeism Cost Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Absenteeism Cost Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of employee absenteeism costs using the 12-step methodology from leading HR research.

## Key Findings

- **Total Absenteeism Cost:** $', format(round(absenteeism_data$total_cost), big.mark = ",", scientific = FALSE), '
- **Cost per Employee:** $', format(round(absenteeism_data$cost_per_employee), big.mark = ",", scientific = FALSE), '
- **Absenteeism Rate:** ', round(absenteeism_data$absenteeism_rate, 2), '%
- **Total Compensation Lost:** $', format(round(absenteeism_data$total_compensation_lost), big.mark = ",", scientific = FALSE), '
- **Supervisor Time Lost:** ', round(absenteeism_data$supervisor_hours_lost, 1), ' hours

## 12-Step Cost Calculation Breakdown

### Step 1: Total Scheduled Hours
- **Calculation:** Total Employees × Hours per Week × Weeks per Year
- **Result:** ', format(absenteeism_data$steps_table$Result[1], big.mark = ","), '

### Step 2: Absenteeism Rate
- **Calculation:** (Hours Lost ÷ Total Scheduled Hours) × 100
- **Result:** ', round(absenteeism_data$absenteeism_rate, 2), '%

### Step 3: Average Annual Salary
- **Calculation:** Weighted Average Hourly Wage × 1,960 hours
- **Result:** ', absenteeism_data$steps_table$Result[3], '

### Step 4: Benefits per Year
- **Calculation:** Average Annual Salary × Benefits Percentage
- **Result:** ', absenteeism_data$steps_table$Result[4], '

### Step 5: Benefits per Week
- **Calculation:** Benefits per Year ÷ Weeks per Year
- **Result:** ', absenteeism_data$steps_table$Result[5], '

### Step 6: Benefits per Hour
- **Calculation:** Benefits per Week ÷ Hours per Week
- **Result:** ', absenteeism_data$steps_table$Result[6], '

### Step 7: Total Compensation per Hour
- **Calculation:** Hourly Wage + Benefits per Hour
- **Result:** ', absenteeism_data$steps_table$Result[7], '

### Step 8: Total Compensation Lost
- **Calculation:** Hours Lost × Total Compensation per Hour
- **Result:** ', absenteeism_data$steps_table$Result[8], '

### Step 9: Supervisor Hours Lost
- **Calculation:** (Supervisor Hours per Week ÷ 5) × Number of Supervisors × Working Days per Year
- **Result:** ', absenteeism_data$steps_table$Result[9], '

### Step 10: Supervisor Total Compensation
- **Calculation:** Supervisor Hourly Wage + (Supervisor Hourly Wage × Benefits Percentage)
- **Result:** ', absenteeism_data$steps_table$Result[10], '

### Step 11: Total Supervisor Salary Lost
- **Calculation:** Supervisor Hours Lost × Supervisor Total Compensation
- **Result:** ', absenteeism_data$steps_table$Result[11], '

### Step 12: Total Absenteeism Costs
- **Calculation:** Total Compensation Lost + Supervisor Salary Lost + Substitute Costs + Productivity Loss
- **Result:** ', absenteeism_data$steps_table$Result[12], '

## Cost Components

- **Employee Compensation Lost:** $', format(round(absenteeism_data$total_compensation_lost), big.mark = ",", scientific = FALSE), '
- **Supervisor Time Costs:** $', format(round(absenteeism_data$total_supervisor_salary_lost), big.mark = ",", scientific = FALSE), '
- **Substitute Employee Costs:** $', format(round(absenteeism_data$substitute_employee_costs), big.mark = ",", scientific = FALSE), '
- **Productivity Loss:** $', format(round(absenteeism_data$productivity_loss), big.mark = ",", scientific = FALSE), '

## Methodology

This analysis follows the 12-step absenteeism costing methodology developed by Cascio, Boudreau, and Fink (2019), which provides a comprehensive framework for calculating the true cost of employee absenteeism.

## Strategic Recommendations

Based on the analysis, consider the following strategies to reduce absenteeism costs:

1. **Improve Health and Wellness Programs**
   - Implement comprehensive wellness initiatives
   - Provide health screenings and preventive care
   - Offer flexible work arrangements

2. **Enhance Employee Engagement**
   - Strengthen workplace culture
   - Improve communication and feedback
   - Recognize and reward performance

3. **Optimize Absence Management**
   - Streamline absence reporting processes
   - Implement consistent policies
   - Provide manager training

4. **Monitor and Analyze Trends**
   - Track absence patterns by department
   - Identify root causes of absenteeism
   - Measure intervention effectiveness

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      }
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # HC ROI PDF Export
  output$export_hcroi_pdf <- downloadHandler(
    filename = function() {
      paste0("Human_Capital_ROI_Analysis_", user_name(), "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
    },
    content = function(file) {
      temp_rmd <- tempfile(fileext = ".Rmd")
      
      # Get HC ROI data
      roi_data <- hc_roi_results$roi_data()
      
      if (is.null(roi_data)) {
        # Create placeholder content if no data
        rmd_content <- paste0('
---
title: "Human Capital ROI Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Human Capital ROI Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of Human Capital Return on Investment (ROI) metrics based on established methodologies.

## Instructions

Please run the Human Capital ROI calculation in the app to generate detailed analysis results.

## Key Metrics

### Human Capital Revenue Factor (HCRF)
- **Definition:** Revenue per full-time equivalent (FTE)
- **Formula:** Revenue / Total FTEs
- **Business Impact:** Measures revenue generation efficiency per employee

### Human Capital Cost Factor (HCCF)
- **Definition:** Comprehensive measure of workforce costs
- **Components:** Pay & Benefits + Contingent Costs + Absence Costs + Turnover Costs
- **Business Impact:** Total cost of human capital investment

### Human Capital Value Add (HCVA)
- **Definition:** Profitability per FTE (adjusted for human capital costs)
- **Formula:** (Revenue - Adjusted Expenses) / Total FTEs
- **Business Impact:** Value created per employee

### Human Capital Return on Investment (HCROI)
- **Definition:** Return on human capital investment
- **Formula:** (Revenue - Adjusted Expenses) / Human Capital Cost Factor
- **Business Impact:** Overall ROI of human capital investment

### HCROI Dollar per Employee
- **Definition:** Dollar return per employee invested in human capital
- **Formula:** (Revenue - Adjusted Expenses) / Total FTEs
- **Business Impact:** Direct financial impact per employee

## References

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      } else {
        # Create detailed content with actual data
        rmd_content <- paste0('
---
title: "Human Capital ROI Analysis Report"
author: "', user_name(), '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
---

# Human Capital ROI Analysis Report

**Generated by:** ', user_name(), '  
**Date:** ', format(Sys.Date(), "%B %d, %Y"), '

## Executive Summary

This report provides a comprehensive analysis of Human Capital Return on Investment (ROI) metrics based on established methodologies from leading HR research.

## Key Findings

- **Human Capital Revenue Factor (HCRF):** $', format(round(roi_data$hcrf, 2), big.mark = ",", scientific = FALSE), '
- **Human Capital Cost Factor (HCCF):** $', format(round(roi_data$hccf, 2), big.mark = ",", scientific = FALSE), '
- **Human Capital Value Add (HCVA):** $', format(round(roi_data$hcva, 2), big.mark = ",", scientific = FALSE), '
- **Human Capital Return on Investment (HCROI):** ', format(round(roi_data$hcroi, 2), big.mark = ",", scientific = FALSE), ' (', format(round(roi_data$hcroi * 100, 1), big.mark = ",", scientific = FALSE), '%)
- **HCROI Dollar per Employee:** $', format(round(roi_data$hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), '

## Detailed Calculations

### Human Capital Revenue Factor (HCRF)
- **Definition:** Revenue per full-time equivalent (FTE)
- **Formula:** Revenue / Total FTEs
- **Calculation:** $', format(roi_data$calculations_table$Calculation[1], big.mark = ",", scientific = FALSE), '
- **Result:** $', format(round(roi_data$hcrf, 2), big.mark = ",", scientific = FALSE), '

### Human Capital Cost Factor (HCCF)
- **Definition:** Comprehensive measure of workforce costs
- **Formula:** Pay & Benefits + Contingent Costs + Absence Costs + Turnover Costs
- **Calculation:** ', roi_data$calculations_table$Calculation[2], '
- **Result:** $', format(round(roi_data$hccf, 2), big.mark = ",", scientific = FALSE), '

### Human Capital Value Add (HCVA)
- **Definition:** Profitability per FTE (adjusted for human capital costs)
- **Formula:** (Revenue - Adjusted Expenses) / Total FTEs
- **Calculation:** ', roi_data$calculations_table$Calculation[3], '
- **Result:** $', format(round(roi_data$hcva, 2), big.mark = ",", scientific = FALSE), '

### Human Capital Return on Investment (HCROI)
- **Definition:** Return on human capital investment
- **Formula:** (Revenue - Adjusted Expenses) / Human Capital Cost Factor
- **Calculation:** ', roi_data$calculations_table$Calculation[4], '
- **Result:** ', format(round(roi_data$hcroi, 2), big.mark = ",", scientific = FALSE), ' (', format(round(roi_data$hcroi * 100, 1), big.mark = ",", scientific = FALSE), '%)

### HCROI Dollar per Employee
- **Definition:** Dollar return per employee invested in human capital
- **Formula:** (Revenue - Adjusted Expenses) / Total FTEs
- **Calculation:** ', roi_data$calculations_table$Calculation[5], '
- **Result:** $', format(round(roi_data$hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), '

## Cost Factor Breakdown

### Pay & Benefits
- **Amount:** $', format(round(roi_data$analysis_data$Cost[1]), big.mark = ",", scientific = FALSE), '
- **Percentage of HCCF:** ', round(roi_data$analysis_data$Percentage[1], 1), '%

### Contingent Costs
- **Amount:** $', format(round(roi_data$analysis_data$Cost[2]), big.mark = ",", scientific = FALSE), '
- **Percentage of HCCF:** ', round(roi_data$analysis_data$Percentage[2], 1), '%

### Absence Costs
- **Amount:** $', format(round(roi_data$analysis_data$Cost[3]), big.mark = ",", scientific = FALSE), '
- **Percentage of HCCF:** ', round(roi_data$analysis_data$Percentage[3], 1), '%

### Turnover Costs
- **Amount:** $', format(round(roi_data$analysis_data$Cost[4]), big.mark = ",", scientific = FALSE), '
- **Percentage of HCCF:** ', round(roi_data$analysis_data$Percentage[4], 1), '%

## Business Impact Analysis

### Revenue Generation Efficiency
The HCRF of $', format(round(roi_data$hcrf, 2), big.mark = ",", scientific = FALSE), ' indicates the revenue generated per employee. This metric helps assess workforce productivity and revenue generation efficiency.

### Cost Management
The HCCF of $', format(round(roi_data$hccf, 2), big.mark = ",", scientific = FALSE), ' represents the total investment in human capital. This comprehensive measure includes all workforce-related costs.

### Value Creation
The HCVA of $', format(round(roi_data$hcva, 2), big.mark = ",", scientific = FALSE), ' shows the value created per employee after accounting for human capital costs. This metric indicates the profitability contribution of each employee.

### Return on Investment
The HCROI of ', format(round(roi_data$hcroi, 2), big.mark = ",", scientific = FALSE), ' (', format(round(roi_data$hcroi * 100, 1), big.mark = ",", scientific = FALSE), '%) measures the overall return on human capital investment. A value greater than 1.0 indicates positive ROI.

### Per-Employee Impact
The HCROI Dollar per Employee of $', format(round(roi_data$hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), ' represents the direct financial impact per employee invested in human capital.

## Strategic Recommendations

Based on the analysis, consider the following strategies to improve human capital ROI:

1. **Optimize Workforce Costs**
   - Review and optimize compensation structures
   - Implement cost-effective benefits programs
   - Reduce contingent worker costs where possible

2. **Improve Productivity**
   - Invest in employee development and training
   - Implement performance management systems
   - Enhance workplace engagement initiatives

3. **Reduce Absenteeism and Turnover**
   - Develop retention strategies
   - Implement wellness programs
   - Improve work-life balance initiatives

4. **Monitor and Benchmark**
   - Track metrics over time
   - Compare against industry benchmarks
   - Set improvement targets

## References

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated by HRIS Analytics Suite*
')
      }
      
      writeLines(rmd_content, temp_rmd)
      rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      unlink(temp_rmd)
    }
  )
  
  # Cross-module communication
  observe({
    # Example: Use turnover data in other modules
    turnover_data <- enhanced_turnover_results$turnover_costs()
    if (!is.null(turnover_data)) {
      # Update other modules with turnover data
      # This can be expanded based on specific needs
    }
  })
}

# Run the application
shinyApp(ui = ui, server = server) 