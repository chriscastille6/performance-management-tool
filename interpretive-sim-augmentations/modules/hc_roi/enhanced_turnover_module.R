# Enhanced Turnover Costing Module
# Complete implementation of all features from teaching materials

library(dplyr)
library(plotly)
library(DT)

# Enhanced UI Component for Turnover Costing
enhanced_turnover_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      box(
        title = "Organizational Parameters",
        width = 4,
        numericInput(ns("total_employees"), "Total Employees", value = 100, min = 10, max = 10000),
        numericInput(ns("turnover_rate"), "Annual Turnover Rate (%)", value = 15, min = 0, max = 100, step = 0.1),
        helpText("The percentage of employees who leave the organization annually"),
        hr(),
        h5("Employee Information"),
        verbatimTextOutput(ns("employees_turning_over"))
      ),
      box(
        title = "Wage Parameters",
        width = 4,
        numericInput(ns("avg_hourly_wage"), "Average Hourly Wage ($)", value = 25, min = 10, max = 100),
        numericInput(ns("hr_specialist_wage"), "HR Specialist Hourly Wage ($)", value = 32.31, min = 20, max = 100),
        helpText("Wages used for calculating various cost components"),
        hr(),
        h5("Cost Impact"),
        verbatimTextOutput(ns("wage_impact_summary"))
      ),
      box(
        title = "Cost Parameters",
        width = 4,
        numericInput(ns("exit_interview_hours"), "Exit Interview Hours per Employee", value = 1, min = 0.5, max = 5, step = 0.5),
        numericInput(ns("admin_hours_per_hire"), "Admin Hours per Hire", value = 5, min = 1, max = 20),
        numericInput(ns("recruitment_cost"), "Recruitment Cost per Hire ($)", value = 350, min = 100, max = 2000),
        numericInput(ns("training_cost_per_hire"), "Training Cost per Hire ($)", value = 500, min = 100, max = 5000),
        numericInput(ns("unemployment_tax_per_employee"), "Unemployment Tax per Employee ($)", value = 990, min = 0, max = 5000),
        numericInput(ns("days_to_productivity"), "Days to Full Productivity", value = 30, min = 5, max = 90),
        helpText("Time required for new hires to reach full productivity")
      )
    ),
    fluidRow(
      box(
        title = "Turnover Cost Summary",
        width = 12,
        fluidRow(
          column(3, valueBoxOutput(ns("total_turnover_cost"), width = 12)),
          column(3, valueBoxOutput(ns("turnover_cost_per_employee"), width = 12)),
          column(3, valueBoxOutput(ns("employees_affected"), width = 12)),
          column(3, valueBoxOutput(ns("turnover_percentage"), width = 12))
        )
      )
    ),
    fluidRow(
      box(
        title = "Cost Breakdown by Category",
        width = 8,
        plotlyOutput(ns("turnover_cost_breakdown")),
        helpText("Hover over bars to see detailed calculation explanations")
      ),
      box(
        title = "Cost Category Details",
        width = 4,
        tabsetPanel(
          tabPanel("Separation",
                   h5("Exit Interview Costs"),
                   verbatimTextOutput(ns("exit_interview_details")),
                   h5("Administrative Costs"),
                   verbatimTextOutput(ns("admin_details")),
                   h5("Unemployment Tax"),
                   verbatimTextOutput(ns("unemployment_details"))
          ),
          tabPanel("Replacement",
                   h5("Recruitment Costs"),
                   verbatimTextOutput(ns("recruitment_details")),
                   h5("Pre-Employment Admin"),
                   verbatimTextOutput(ns("pre_employment_details")),
                   h5("Interview Costs"),
                   verbatimTextOutput(ns("interview_details"))
          ),
          tabPanel("Training",
                   h5("Training Costs"),
                   verbatimTextOutput(ns("training_details"))
          ),
          tabPanel("Productivity",
                   h5("Lost Productivity"),
                   verbatimTextOutput(ns("productivity_details"))
          )
        )
      )
    ),
    fluidRow(
      box(
        title = "Detailed Cost Analysis",
        width = 12,
        DTOutput(ns("detailed_cost_table")),
        helpText("Complete breakdown of all turnover cost components")
      )
    ),
    fluidRow(
      box(
        title = "Scenario Analysis",
        width = 6,
        h5("Parameter Sensitivity"),
        plotlyOutput(ns("sensitivity_plot")),
        helpText("How changes in key parameters affect total costs")
      ),
      box(
        title = "Cost Optimization Insights",
        width = 6,
        h5("Potential Savings"),
        verbatimTextOutput(ns("optimization_insights")),
        h5("Recommendations"),
        verbatimTextOutput(ns("recommendations"))
      )
    )
  )
}

# Enhanced Server Component for Turnover Costing
enhanced_turnover_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive calculations
    turnover_costs <- reactive({
      req(input$total_employees, input$turnover_rate)
      
      total_employees <- input$total_employees
      turnover_rate <- input$turnover_rate / 100
      employees_turning_over <- total_employees * turnover_rate
      
      # 1. Separation Costs
      exit_interview_cost <- employees_turning_over * input$exit_interview_hours * input$hr_specialist_wage
      admin_cost <- employees_turning_over * input$hr_specialist_wage
      unemployment_tax_cost <- employees_turning_over * input$unemployment_tax_per_employee
      separation_costs <- exit_interview_cost + admin_cost + unemployment_tax_cost
      
      # 2. Replacement Costs
      recruitment_cost_total <- employees_turning_over * input$recruitment_cost
      pre_employment_admin_cost <- employees_turning_over * input$admin_hours_per_hire * input$hr_specialist_wage
      interview_cost <- employees_turning_over * 3 * input$hr_specialist_wage # 3 candidates per role
      replacement_costs <- recruitment_cost_total + pre_employment_admin_cost + interview_cost
      
      # 3. Training Costs
      training_costs <- employees_turning_over * input$training_cost_per_hire
      
      # 4. Performance Costs (Lost Productivity)
      working_hours_per_day <- 8
      lost_productivity_cost <- employees_turning_over * input$avg_hourly_wage * input$days_to_productivity * working_hours_per_day
      
      # Total calculations
      total_turnover_cost <- separation_costs + replacement_costs + training_costs + lost_productivity_cost
      cost_per_employee <- total_turnover_cost / total_employees
      
      # Detailed breakdown
      detailed_breakdown <- data.frame(
        Category = c("Separation Costs", "Replacement Costs", "Training Costs", "Lost Productivity"),
        Subcategory = c("Exit Interviews", "Recruitment", "Training", "Productivity Loss"),
        Cost = c(separation_costs, replacement_costs, training_costs, lost_productivity_cost),
        Cost_Per_Employee = c(separation_costs/total_employees, replacement_costs/total_employees, 
                             training_costs/total_employees, lost_productivity_cost/total_employees),
        Percentage = c(separation_costs/total_turnover_cost*100, replacement_costs/total_turnover_cost*100,
                      training_costs/total_turnover_cost*100, lost_productivity_cost/total_turnover_cost*100),
        Details = c(
          paste0("Exit interviews: $", format(round(exit_interview_cost), big.mark = ","), 
                 ", Admin: $", format(round(admin_cost), big.mark = ","),
                 ", Unemployment tax: $", format(round(unemployment_tax_cost), big.mark = ",")),
          paste0("Recruitment: $", format(round(recruitment_cost_total), big.mark = ","),
                 ", Pre-employment admin: $", format(round(pre_employment_admin_cost), big.mark = ","),
                 ", Interviews: $", format(round(interview_cost), big.mark = ",")),
          paste0("Training cost per hire: $", input$training_cost_per_hire),
          paste0("Days to productivity: ", input$days_to_productivity, " days")
        )
      )
      
      return(list(
        total_cost = total_turnover_cost,
        cost_per_employee = cost_per_employee,
        employees_turning_over = employees_turning_over,
        separation_costs = separation_costs,
        replacement_costs = replacement_costs,
        training_costs = training_costs,
        lost_productivity_cost = lost_productivity_cost,
        detailed_breakdown = detailed_breakdown,
        exit_interview_cost = exit_interview_cost,
        admin_cost = admin_cost,
        unemployment_tax_cost = unemployment_tax_cost,
        recruitment_cost_total = recruitment_cost_total,
        pre_employment_admin_cost = pre_employment_admin_cost,
        interview_cost = interview_cost
      ))
    })
    
    # Outputs
    output$employees_turning_over <- renderText({
      req(turnover_costs())
      paste0("Employees turning over: ", round(turnover_costs()$employees_turning_over, 1))
    })
    
    output$wage_impact_summary <- renderText({
      req(turnover_costs())
      paste0("Avg wage impact: $", format(round(turnover_costs()$lost_productivity_cost), big.mark = ","))
    })
    
    output$total_turnover_cost <- renderValueBox({
      req(turnover_costs())
      valueBox(
        paste0("$", format(round(turnover_costs()$total_cost), big.mark = ",")),
        "Total Turnover Cost",
        color = "red"
      )
    })
    
    output$turnover_cost_per_employee <- renderValueBox({
      req(turnover_costs())
      valueBox(
        paste0("$", format(round(turnover_costs()$cost_per_employee), big.mark = ",")),
        "Cost per Employee",
        color = "orange"
      )
    })
    
    output$employees_affected <- renderValueBox({
      req(turnover_costs())
      valueBox(
        round(turnover_costs()$employees_turning_over, 1),
        "Employees Affected",
        color = "blue"
      )
    })
    
    output$turnover_percentage <- renderValueBox({
      req(turnover_costs())
      valueBox(
        paste0(input$turnover_rate, "%"),
        "Turnover Rate",
        color = "yellow"
      )
    })
    
    output$turnover_cost_breakdown <- renderPlotly({
      req(turnover_costs())
      plot_ly(turnover_costs()$detailed_breakdown, x = ~Category, y = ~Cost, type = 'bar',
              marker = list(color = c('#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4')),
              text = ~Details, hoverinfo = 'text') %>%
        layout(title = "Turnover Cost Breakdown by Category",
               xaxis = list(title = "Cost Category"),
               yaxis = list(title = "Cost ($)"))
    })
    
    # Detailed cost outputs
    output$exit_interview_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$exit_interview_cost), big.mark = ","))
    })
    
    output$admin_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$admin_cost), big.mark = ","))
    })
    
    output$unemployment_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$unemployment_tax_cost), big.mark = ","))
    })
    
    output$recruitment_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$recruitment_cost_total), big.mark = ","))
    })
    
    output$pre_employment_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$pre_employment_admin_cost), big.mark = ","))
    })
    
    output$interview_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$interview_cost), big.mark = ","))
    })
    
    output$training_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$training_costs), big.mark = ","))
    })
    
    output$productivity_details <- renderText({
      req(turnover_costs())
      paste0("$", format(round(turnover_costs()$lost_productivity_cost), big.mark = ","))
    })
    
    output$detailed_cost_table <- renderDT({
      req(turnover_costs())
      datatable(turnover_costs()$detailed_breakdown %>%
                  mutate(across(where(is.numeric), ~round(., 2))) %>%
                  rename(
                    "Category" = Category,
                    "Subcategory" = Subcategory,
                    "Total Cost ($)" = Cost,
                    "Cost per Employee ($)" = Cost_Per_Employee,
                    "Percentage of Total (%)" = Percentage,
                    "Calculation Details" = Details
                  ),
                options = list(pageLength = 10, scrollX = TRUE))
    })
    
    # Sensitivity analysis
    output$sensitivity_plot <- renderPlotly({
      req(turnover_costs())
      
      # Create sensitivity data
      base_turnover_rate <- input$turnover_rate
      sensitivity_data <- data.frame(
        Turnover_Rate = seq(max(1, base_turnover_rate - 10), min(100, base_turnover_rate + 10), by = 2),
        stringsAsFactors = FALSE
      )
      
      sensitivity_data$Total_Cost <- sapply(sensitivity_data$Turnover_Rate, function(rate) {
        employees_turning_over <- input$total_employees * (rate / 100)
        # Simplified calculation for sensitivity
        separation_costs <- employees_turning_over * (input$exit_interview_hours * input$hr_specialist_wage + 
                                                     input$hr_specialist_wage + input$unemployment_tax_per_employee)
        replacement_costs <- employees_turning_over * (input$recruitment_cost + 
                                                      input$admin_hours_per_hire * input$hr_specialist_wage + 
                                                      3 * input$hr_specialist_wage)
        training_costs <- employees_turning_over * input$training_cost_per_hire
        productivity_costs <- employees_turning_over * input$avg_hourly_wage * input$days_to_productivity * 8
        separation_costs + replacement_costs + training_costs + productivity_costs
      })
      
      plot_ly(sensitivity_data, x = ~Turnover_Rate, y = ~Total_Cost, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#2E86AB', width = 3),
              marker = list(size = 6, color = '#2E86AB')) %>%
        layout(title = "Sensitivity: Turnover Rate vs Total Cost",
               xaxis = list(title = "Turnover Rate (%)"),
               yaxis = list(title = "Total Cost ($)"))
    })
    
    # Optimization insights
    output$optimization_insights <- renderText({
      req(turnover_costs())
      
      insights <- c()
      
      # Analyze cost components
      if (turnover_costs()$lost_productivity_cost > turnover_costs()$total_cost * 0.6) {
        insights <- c(insights, "• High productivity loss - consider improving onboarding")
      }
      
      if (turnover_costs()$training_costs < turnover_costs()$total_cost * 0.1) {
        insights <- c(insights, "• Low training investment - consider increasing training")
      }
      
      if (turnover_costs()$separation_costs > turnover_costs()$total_cost * 0.3) {
        insights <- c(insights, "• High separation costs - review exit processes")
      }
      
      if (length(insights) == 0) {
        insights <- "• Cost distribution appears balanced"
      }
      
      paste(insights, collapse = "\n")
    })
    
    output$recommendations <- renderText({
      req(turnover_costs())
      
      recommendations <- c()
      
      if (input$turnover_rate > 20) {
        recommendations <- c(recommendations, "• High turnover rate - implement retention strategies")
      }
      
      if (input$days_to_productivity > 45) {
        recommendations <- c(recommendations, "• Long productivity ramp-up - improve training programs")
      }
      
      if (input$recruitment_cost < 500) {
        recommendations <- c(recommendations, "• Low recruitment investment - consider quality vs cost")
      }
      
      if (length(recommendations) == 0) {
        recommendations <- "• Current parameters appear reasonable"
      }
      
      paste(recommendations, collapse = "\n")
    })
    
    # Return reactive values for use in main app
    list(
      turnover_costs = turnover_costs,
      total_cost = reactive(turnover_costs()$total_cost),
      cost_per_employee = reactive(turnover_costs()$cost_per_employee)
    )
  })
} 