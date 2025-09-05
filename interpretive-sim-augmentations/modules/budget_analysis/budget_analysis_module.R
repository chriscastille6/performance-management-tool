# Budget Analysis Module
# This module provides Sankey budget visualization and priority-action alignment analysis
# Updated with Tableau 10 color scheme and enhanced Sankey diagram with dollar values

library(dplyr)
library(plotly)
library(DT)
library(networkD3)

# Tableau 10 Color Palette
tableau_10_colors <- c(
  "#4E79A7",  # Blue
  "#F28E2C",  # Orange
  "#E15759",  # Red
  "#76B7B2",  # Teal
  "#59A14F",  # Green
  "#EDC949",  # Yellow
  "#AF7AA1",  # Purple
  "#FF9DA7",  # Pink
  "#9C755F",  # Brown
  "#BAB0AB"   # Gray
)

# UI Component for Budget Analysis Module
budget_analysis_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      box(
        title = "Budget Priority Settings",
        p("Rate the importance of each budget area (1-10 scale):"),
        sliderInput(ns("staffing_priority"), "Staffing Priority", min = 1, max = 10, value = 7, step = 1),
        sliderInput(ns("training_priority"), "Training Priority", min = 1, max = 10, value = 6, step = 1),
        sliderInput(ns("compensation_priority"), "Compensation Priority", min = 1, max = 10, value = 8, step = 1),
        sliderInput(ns("admin_priority"), "Administrative Priority", min = 1, max = 10, value = 4, step = 1),
        actionButton(ns("update_priorities"), "Update Priorities", class = "btn-primary"),
        width = 6
      ),
      box(
        title = "Budget Allocation (Based on HR Management Interpretive Simulation)",
        p("Set your actual budget allocations:"),
        numericInput(ns("total_budget"), "Total Budget ($)", value = 1400000, min = 100000, step = 10000),
        numericInput(ns("staffing_budget"), "Staffing Budget ($)", value = 128000, min = 0, step = 1000),
        numericInput(ns("wages_benefits_budget"), "Wages and Benefits ($)", value = 5910, min = 0, step = 100),
        numericInput(ns("training_budget"), "Training and Development ($)", value = 167800, min = 0, step = 1000),
        numericInput(ns("employee_relations_budget"), "Employee Relations/Other ($)", value = 48000, min = 0, step = 1000),
        actionButton(ns("update_budget"), "Update Budget", class = "btn-success"),
        width = 6
      )
    ),
    fluidRow(
      box(
        title = "Priority-Action Alignment",
        valueBoxOutput(ns("alignment_score"), width = 12),
        plotlyOutput(ns("priority_vs_action")),
        width = 12
      )
    ),
    fluidRow(
      box(
        title = "HR Budget Sankey Diagram (with Dollar Values)",
        p("Interactive flow diagram showing budget allocation from the HR Management Interpretive Simulation"),
        plotlyOutput(ns("budget_sankey")),
        width = 12
      )
    ),
    fluidRow(
      box(
        title = "Budget Breakdown",
        plotlyOutput(ns("budget_pie")),
        width = 6
      ),
      box(
        title = "Budget Summary Table",
        DTOutput(ns("budget_summary")),
        width = 6
      )
    ),
    fluidRow(
      box(
        title = "Scenario Analysis",
        selectInput(ns("scenario"), "Select Scenario", 
                   choices = c("Current", "High Training Focus", "High Compensation Focus", "Balanced")),
        actionButton(ns("run_scenario"), "Run Scenario", class = "btn-info"),
        plotlyOutput(ns("scenario_comparison")),
        width = 12
      )
    )
  )
}

# Server Component for Budget Analysis Module
budget_analysis_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values
    budget_data <- reactiveVal(NULL)
    priority_data <- reactiveVal(NULL)
    scenario_data <- reactiveVal(NULL)
    
    # Calculate priority weights
    calculate_weights <- function(staffing, training, compensation, admin) {
      total <- staffing + training + compensation + admin
      return(list(
        staffing = staffing / total,
        training = training / total,
        compensation = compensation / total,
        admin = admin / total
      ))
    }
    
    # Calculate alignment score
    calculate_alignment <- function(priorities, actual) {
      # Normalize actual allocations to percentages
      total_actual <- sum(actual)
      actual_pct <- actual / total_actual
      
      # Calculate correlation between priorities and actual allocations
      correlation <- cor(priorities, actual_pct)
      
      # Calculate alignment score (0-100)
      alignment_score <- max(0, correlation * 100)
      
      return(alignment_score)
    }
    
    # Update priorities
    observeEvent(input$update_priorities, {
      weights <- calculate_weights(
        input$staffing_priority,
        input$training_priority,
        input$compensation_priority,
        input$admin_priority
      )
      
      priority_data(list(
        staffing = weights$staffing,
        training = weights$training,
        compensation = weights$compensation,
        admin = weights$admin,
        raw_scores = c(input$staffing_priority, input$training_priority, 
                      input$compensation_priority, input$admin_priority)
      ))
    })
    
    # Update budget
    observeEvent(input$update_budget, {
      budget_data(list(
        staffing = input$staffing_budget,
        wages_benefits = input$wages_benefits_budget,
        training = input$training_budget,
        employee_relations = input$employee_relations_budget,
        total = input$total_budget
      ))
    })
    
    # Generate enhanced Sankey data with dollar values using plotly
    generate_sankey_data <- function(budget) {
      # Create nodes based on HR Management Interpretive Simulation structure
      # Training breakdown: New/Promoted Employees, Managers, Safety, Quality
      # Benefits breakdown: Holidays, Retirement, Health, Other
      nodes <- c(
        "Total HR Budget",
        "Staffing", "Wages & Benefits", "Training & Development", "Employee Relations",
        "Recruitment", "Retention",
        "Holidays", "Retirement", "Health", "Other Benefits",
        "New/Promoted Employees", "Managers", "Safety", "Quality",
        "HR Systems", "Compliance", "Employee Programs"
      )
      
      # Create links with realistic proportions based on sample reports
      # Training breakdown: 51,800 + 15,000 + 50,000 + 51,000 = 167,800
      training_breakdown <- c(51800, 15000, 50000, 51000)
      training_breakdown <- training_breakdown * (budget$training / sum(training_breakdown))
      
      # Benefits breakdown: Based on sample data
      benefits_breakdown <- c(0, 0, 0, 5910)  # Holidays, Retirement, Health, Other
      if (sum(benefits_breakdown) > 0) {
        benefits_breakdown <- benefits_breakdown * (budget$wages_benefits / sum(benefits_breakdown))
      } else {
        benefits_breakdown <- c(0, 0, 0, budget$wages_benefits)
      }
      
      source <- c(
        0, 0, 0, 0,  # From Total HR Budget
        1, 1,  # From Staffing
        2, 2, 2, 2,  # From Wages & Benefits
        3, 3, 3, 3,  # From Training & Development
        4, 4, 4  # From Employee Relations
      )
      
      target <- c(
        1, 2, 3, 4,  # To main categories
        5, 6,  # To staffing subcategories
        7, 8, 9, 10,  # To benefits subcategories
        11, 12, 13, 14,  # To training subcategories
        15, 16, 17  # To administrative subcategories
      )
      
      value <- c(
        budget$staffing, budget$wages_benefits, budget$training, budget$employee_relations,
        budget$staffing * 0.65, budget$staffing * 0.35,  # Recruitment vs Retention
        benefits_breakdown,  # Benefits breakdown
        training_breakdown,  # Training breakdown
        budget$employee_relations * 0.40, budget$employee_relations * 0.35, budget$employee_relations * 0.25  # Systems, Compliance, Programs
      )
      
      return(list(nodes = nodes, source = source, target = target, value = value))
    }
    
    # Outputs
    output$alignment_score <- renderValueBox({
      req(budget_data(), priority_data())
      
      priorities <- c(priority_data()$staffing, priority_data()$training, 
                     priority_data()$compensation, priority_data()$admin)
      actual <- c(budget_data()$staffing, budget_data()$training, 
                 budget_data()$wages_benefits, budget_data()$employee_relations)
      
      alignment <- calculate_alignment(priorities, actual)
      
      color <- if(alignment >= 80) "green" else if(alignment >= 60) "yellow" else "red"
      
      valueBox(
        paste0(round(alignment, 1), "%"),
        "Priority-Action Alignment Score",
        color = color
      )
    })
    
    output$priority_vs_action <- renderPlotly({
      req(budget_data(), priority_data())
      
      categories <- c("Staffing", "Training", "Wages & Benefits", "Employee Relations")
      priorities <- c(priority_data()$staffing, priority_data()$training, 
                     priority_data()$compensation, priority_data()$admin)
      actual_pct <- c(budget_data()$staffing, budget_data()$training, 
                     budget_data()$wages_benefits, budget_data()$employee_relations) / budget_data()$total
      
      plot_data <- data.frame(
        Category = categories,
        Priority = priorities * 100,
        Actual = actual_pct * 100
      )
      
      plot_ly(plot_data, x = ~Category) %>%
        add_trace(y = ~Priority, type = 'bar', name = 'Stated Priority (%)', 
                 marker = list(color = tableau_10_colors[1])) %>%
        add_trace(y = ~Actual, type = 'bar', name = 'Actual Allocation (%)', 
                 marker = list(color = tableau_10_colors[2])) %>%
        layout(title = "Priority vs. Actual Budget Allocation",
               xaxis = list(title = "Budget Category"),
               yaxis = list(title = "Percentage"),
               barmode = 'group')
    })
    
    output$budget_sankey <- renderPlotly({
      req(budget_data())
      
      sankey_data <- generate_sankey_data(budget_data())
      
      # Create plotly Sankey with dollar value annotations
      fig <- plot_ly(
        type = "sankey",
        orientation = "h",
        node = list(
          label = sankey_data$nodes,
          color = tableau_10_colors[1:length(sankey_data$nodes)],
          pad = 15,
          thickness = 20,
          line = list(color = "black", width = 0.5)
        ),
        link = list(
          source = sankey_data$source,
          target = sankey_data$target,
          value = sankey_data$value,
          color = sapply(sankey_data$source, function(x) paste0(tableau_10_colors[x + 1], "40"))
        )
      ) %>%
        layout(
          title = list(
            text = "HR Budget Flow with Dollar Values",
            font = list(size = 16)
          ),
          font = list(size = 10),
          height = 600
        )
      
      # Add dollar value annotations
      node_positions <- list()
      for (i in 1:length(sankey_data$nodes)) {
        # Calculate total value for this node
        node_value <- sum(sankey_data$value[sankey_data$source == (i-1)])
        if (node_value > 0) {
          # Position annotations based on node type and position
          # First level nodes (left side)
          if (i <= 4) {
            x_pos <- 0.1
            y_pos <- 0.2 + (i-1) * 0.2
          } else {
            # Second level nodes (right side)
            x_pos <- 0.8
            y_pos <- 0.1 + (i-5) * 0.15
          }
          
          node_positions[[i]] <- list(
            x = x_pos,
            y = y_pos,
            text = paste0("$", format(node_value, big.mark = ",")),
            showarrow = FALSE,
            font = list(size = 11, color = "black", weight = "bold"),
            bgcolor = "rgba(255, 255, 255, 0.9)",
            bordercolor = tableau_10_colors[i],
            borderwidth = 2,
            xanchor = "center",
            yanchor = "middle"
          )
        }
      }
      
      # Add annotations if we have node positions
      if (length(node_positions) > 0) {
        fig <- fig %>% add_annotations(
          x = sapply(node_positions, function(x) x$x),
          y = sapply(node_positions, function(x) x$y),
          text = sapply(node_positions, function(x) x$text),
          showarrow = sapply(node_positions, function(x) x$showarrow),
          font = sapply(node_positions, function(x) x$font, simplify = FALSE),
          bgcolor = sapply(node_positions, function(x) x$bgcolor),
          bordercolor = sapply(node_positions, function(x) x$bordercolor),
          borderwidth = sapply(node_positions, function(x) x$borderwidth)
        )
      }
      
      fig
    })
    
    output$budget_pie <- renderPlotly({
      req(budget_data())
      
      plot_data <- data.frame(
        Category = c("Staffing", "Wages & Benefits", "Training & Development", "Employee Relations"),
        Amount = c(budget_data()$staffing, budget_data()$wages_benefits, 
                  budget_data()$training, budget_data()$employee_relations)
      )
      
      plot_ly(plot_data, labels = ~Category, values = ~Amount, type = 'pie',
              marker = list(colors = tableau_10_colors[1:4])) %>%
        layout(title = "Budget Allocation by Category")
    })
    
    output$budget_summary <- renderDT({
      req(budget_data(), priority_data())
      
      summary_data <- data.frame(
        Category = c("Staffing", "Wages & Benefits", "Training & Development", "Employee Relations", "Total"),
        Budget = c(budget_data()$staffing, budget_data()$wages_benefits, 
                  budget_data()$training, budget_data()$employee_relations, budget_data()$total),
        Percentage = c(budget_data()$staffing, budget_data()$wages_benefits, 
                      budget_data()$training, budget_data()$employee_relations, budget_data()$total) / budget_data()$total * 100,
        Stated_Priority = c(priority_data()$staffing, priority_data()$training, 
                           priority_data()$compensation, priority_data()$admin, NA) * 100
      )
      
      datatable(summary_data %>%
                  mutate(across(where(is.numeric), ~round(., 2))) %>%
                  rename(
                    "Category" = Category,
                    "Budget ($)" = Budget,
                    "Allocation (%)" = Percentage,
                    "Stated Priority (%)" = Stated_Priority
                  ),
                options = list(pageLength = 5, scrollX = TRUE))
    })
    
    # Scenario analysis
    observeEvent(input$run_scenario, {
      scenario <- input$scenario
      
      if (scenario == "Current") {
        scenario_data(budget_data())
      } else if (scenario == "High Training Focus") {
        total <- budget_data()$total
        scenario_data(list(
          staffing = total * 0.25,
          wages_benefits = total * 0.15,
          training = total * 0.40,
          employee_relations = total * 0.20,
          total = total
        ))
      } else if (scenario == "High Compensation Focus") {
        total <- budget_data()$total
        scenario_data(list(
          staffing = total * 0.20,
          wages_benefits = total * 0.45,
          training = total * 0.15,
          employee_relations = total * 0.20,
          total = total
        ))
      } else if (scenario == "Balanced") {
        total <- budget_data()$total
        scenario_data(list(
          staffing = total * 0.30,
          wages_benefits = total * 0.25,
          training = total * 0.25,
          employee_relations = total * 0.20,
          total = total
        ))
      }
    })
    
    output$scenario_comparison <- renderPlotly({
      req(scenario_data())
      
      categories <- c("Staffing", "Wages & Benefits", "Training & Development", "Employee Relations")
      current <- c(budget_data()$staffing, budget_data()$wages_benefits, 
                  budget_data()$training, budget_data()$employee_relations)
      scenario <- c(scenario_data()$staffing, scenario_data()$wages_benefits, 
                   scenario_data()$training, scenario_data()$employee_relations)
      
      plot_data <- data.frame(
        Category = categories,
        Current = current,
        Scenario = scenario
      )
      
      plot_ly(plot_data, x = ~Category) %>%
        add_trace(y = ~Current, type = 'bar', name = 'Current Budget', 
                 marker = list(color = tableau_10_colors[1])) %>%
        add_trace(y = ~Scenario, type = 'bar', name = paste(input$scenario, 'Scenario'), 
                 marker = list(color = tableau_10_colors[2])) %>%
        layout(title = paste("Budget Comparison: Current vs", input$scenario),
               xaxis = list(title = "Budget Category"),
               yaxis = list(title = "Budget Amount ($)"),
               barmode = 'group')
    })
    
    # Return reactive values for use in main app
    list(
      budget_data = budget_data,
      priority_data = priority_data,
      scenario_data = scenario_data
    )
  })
} 