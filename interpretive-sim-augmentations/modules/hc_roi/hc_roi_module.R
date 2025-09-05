# Human Capital ROI Module
# This module provides comprehensive ROI analysis for human capital investments

library(dplyr)
library(plotly)
library(DT)

# UI Component for HC ROI Module
hc_roi_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      box(
        title = "Turnover Cost Calculator",
        numericInput(ns("avg_salary"), "Average Annual Salary", value = 50000, min = 20000, max = 200000),
        numericInput(ns("turnover_rate"), "Turnover Rate (%)", value = 15, min = 0, max = 100, step = 0.1),
        numericInput(ns("hiring_cost"), "Cost per Hire", value = 5000, min = 0),
        numericInput(ns("training_cost"), "Training Cost per New Hire", value = 3000, min = 0),
        numericInput(ns("productivity_loss"), "Productivity Loss During Transition (days)", value = 30, min = 0),
        actionButton(ns("calc_turnover"), "Calculate Turnover Costs", class = "btn-primary"),
        width = 6
      ),
      box(
        title = "Absenteeism Cost Calculator",
        numericInput(ns("avg_daily_salary"), "Average Daily Salary", value = 200, min = 50, max = 1000),
        numericInput(ns("absenteeism_rate"), "Absenteeism Rate (%)", value = 3, min = 0, max = 20, step = 0.1),
        numericInput(ns("workdays_per_year"), "Work Days per Year", value = 250, min = 200, max = 300),
        numericInput(ns("replacement_cost"), "Replacement Cost per Absent Day", value = 50, min = 0),
        actionButton(ns("calc_absenteeism"), "Calculate Absenteeism Costs", class = "btn-primary"),
        width = 6
      )
    ),
    fluidRow(
      box(
        title = "Turnover Cost Results",
        valueBoxOutput(ns("total_turnover_cost"), width = 12),
        valueBoxOutput(ns("turnover_cost_per_employee"), width = 12),
        plotlyOutput(ns("turnover_cost_breakdown")),
        width = 6
      ),
      box(
        title = "Absenteeism Cost Results",
        valueBoxOutput(ns("total_absenteeism_cost"), width = 12),
        valueBoxOutput(ns("absenteeism_cost_per_employee"), width = 12),
        plotlyOutput(ns("absenteeism_cost_breakdown")),
        width = 6
      )
    ),
    fluidRow(
      box(
        title = "Multi-Quarter ROI Dashboard",
        numericInput(ns("quarters"), "Number of Quarters to Project", value = 8, min = 1, max = 20),
        numericInput(ns("revenue_per_employee"), "Revenue per Employee", value = 150000, min = 50000, max = 500000),
        actionButton(ns("project_roi"), "Project ROI", class = "btn-success"),
        width = 12
      )
    ),
    fluidRow(
      box(
        title = "ROI Projection Chart",
        plotlyOutput(ns("roi_projection_plot")),
        width = 12
      )
    ),
    fluidRow(
      box(
        title = "ROI Summary Table",
        DTOutput(ns("roi_summary_table")),
        width = 12
      )
    )
  )
}

# Server Component for HC ROI Module
hc_roi_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values to store calculations
    turnover_costs <- reactiveVal(NULL)
    absenteeism_costs <- reactiveVal(NULL)
    roi_projection <- reactiveVal(NULL)
    
    # Calculate turnover costs
    observeEvent(input$calc_turnover, {
      avg_salary <- input$avg_salary
      turnover_rate <- input$turnover_rate / 100
      hiring_cost <- input$hiring_cost
      training_cost <- input$training_cost
      productivity_loss <- input$productivity_loss
      
      # Calculate costs
      total_employees <- 100 # Assuming 100 employees for calculation
      employees_turning_over <- total_employees * turnover_rate
      
      # Cost components
      separation_costs <- employees_turning_over * (avg_salary * 0.1) # 10% of salary for separation
      hiring_costs <- employees_turning_over * hiring_cost
      training_costs <- employees_turning_over * training_cost
      productivity_loss_costs <- employees_turning_over * (avg_salary / 250) * productivity_loss
      
      total_cost <- separation_costs + hiring_costs + training_costs + productivity_loss_costs
      cost_per_employee <- total_cost / total_employees
      
      turnover_costs(list(
        total_cost = total_cost,
        cost_per_employee = cost_per_employee,
        breakdown = data.frame(
          Component = c("Separation", "Hiring", "Training", "Productivity Loss"),
          Cost = c(separation_costs, hiring_costs, training_costs, productivity_loss_costs)
        )
      ))
    })
    
    # Calculate absenteeism costs
    observeEvent(input$calc_absenteeism, {
      avg_daily_salary <- input$avg_daily_salary
      absenteeism_rate <- input$absenteeism_rate / 100
      workdays_per_year <- input$workdays_per_year
      replacement_cost <- input$replacement_cost
      
      # Calculate costs
      total_employees <- 100 # Assuming 100 employees for calculation
      total_absent_days <- total_employees * workdays_per_year * absenteeism_rate
      
      # Cost components
      salary_costs <- total_absent_days * avg_daily_salary
      replacement_costs <- total_absent_days * replacement_cost
      
      total_cost <- salary_costs + replacement_costs
      cost_per_employee <- total_cost / total_employees
      
      absenteeism_costs(list(
        total_cost = total_cost,
        cost_per_employee = cost_per_employee,
        breakdown = data.frame(
          Component = c("Salary Costs", "Replacement Costs"),
          Cost = c(salary_costs, replacement_costs)
        )
      ))
    })
    
    # Project ROI over multiple quarters
    observeEvent(input$project_roi, {
      quarters <- input$quarters
      revenue_per_employee <- input$revenue_per_employee
      
      # Get current costs
      turnover_data <- turnover_costs()
      absenteeism_data <- absenteeism_costs()
      
      if (!is.null(turnover_data) && !is.null(absenteeism_data)) {
        # Create projection data
        projection_data <- data.frame(
          Quarter = 1:quarters,
          Turnover_Cost = turnover_data$total_cost,
          Absenteeism_Cost = absenteeism_data$total_cost,
          Total_HC_Cost = turnover_data$total_cost + absenteeism_data$total_cost,
          Revenue = 100 * revenue_per_employee, # Assuming 100 employees
          HC_ROI = ((100 * revenue_per_employee) - (turnover_data$total_cost + absenteeism_data$total_cost)) / 
                   (turnover_data$total_cost + absenteeism_data$total_cost) * 100
        )
        
        roi_projection(projection_data)
      }
    })
    
    # Outputs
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
    
    output$turnover_cost_breakdown <- renderPlotly({
      req(turnover_costs())
      plot_ly(turnover_costs()$breakdown, x = ~Component, y = ~Cost, type = 'bar',
              marker = list(color = c('#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4'))) %>%
        layout(title = "Turnover Cost Breakdown",
               xaxis = list(title = "Cost Component"),
               yaxis = list(title = "Cost ($)"))
    })
    
    output$total_absenteeism_cost <- renderValueBox({
      req(absenteeism_costs())
      valueBox(
        paste0("$", format(round(absenteeism_costs()$total_cost), big.mark = ",")),
        "Total Absenteeism Cost",
        color = "yellow"
      )
    })
    
    output$absenteeism_cost_per_employee <- renderValueBox({
      req(absenteeism_costs())
      valueBox(
        paste0("$", format(round(absenteeism_costs()$cost_per_employee), big.mark = ",")),
        "Cost per Employee",
        color = "orange"
      )
    })
    
    output$absenteeism_cost_breakdown <- renderPlotly({
      req(absenteeism_costs())
      plot_ly(absenteeism_costs()$breakdown, x = ~Component, y = ~Cost, type = 'bar',
              marker = list(color = c('#FFE66D', '#FF6B6B'))) %>%
        layout(title = "Absenteeism Cost Breakdown",
               xaxis = list(title = "Cost Component"),
               yaxis = list(title = "Cost ($)"))
    })
    
    output$roi_projection_plot <- renderPlotly({
      req(roi_projection())
      plot_ly(roi_projection(), x = ~Quarter, y = ~HC_ROI, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#2E86AB', width = 3),
              marker = list(size = 8, color = '#2E86AB')) %>%
        layout(title = "Human Capital ROI Projection",
               xaxis = list(title = "Quarter"),
               yaxis = list(title = "ROI (%)"),
               showlegend = FALSE)
    })
    
    output$roi_summary_table <- renderDT({
      req(roi_projection())
      datatable(roi_projection() %>%
                  mutate(across(where(is.numeric), ~round(., 2))) %>%
                  rename(
                    "Quarter" = Quarter,
                    "Turnover Cost ($)" = Turnover_Cost,
                    "Absenteeism Cost ($)" = Absenteeism_Cost,
                    "Total HC Cost ($)" = Total_HC_Cost,
                    "Revenue ($)" = Revenue,
                    "HC ROI (%)" = HC_ROI
                  ),
                options = list(pageLength = 10, scrollX = TRUE))
    })
    
    # Return reactive values for use in main app
    list(
      turnover_costs = turnover_costs,
      absenteeism_costs = absenteeism_costs,
      roi_projection = roi_projection
    )
  })
} 