# Financial Statements Module
# This module provides realistic financial statements that integrate with simulation parameters

library(dplyr)
library(plotly)
library(DT)

# UI Component for Financial Statements Module
financial_statements_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      box(
        title = "Company Parameters",
        numericInput(ns("revenue_per_employee"), "Revenue per Employee", value = 150000, min = 50000, max = 500000),
        numericInput(ns("total_employees"), "Total Employees", value = 100, min = 10, max = 1000),
        numericInput(ns("avg_salary"), "Average Salary", value = 50000, min = 20000, max = 200000),
        numericInput(ns("turnover_rate"), "Turnover Rate (%)", value = 15, min = 0, max = 50, step = 0.1),
        numericInput(ns("training_budget"), "Training Budget", value = 200000, min = 0),
        numericInput(ns("admin_costs"), "Administrative Costs", value = 100000, min = 0),
        actionButton(ns("generate_financials"), "Generate Financial Statements", class = "btn-primary"),
        width = 6
      ),
      box(
        title = "Financial Metrics",
        valueBoxOutput(ns("total_revenue"), width = 12),
        valueBoxOutput(ns("total_costs"), width = 12),
        valueBoxOutput(ns("net_income"), width = 12),
        valueBoxOutput(ns("hc_roi"), width = 12),
        width = 6
      )
    ),
    fluidRow(
      tabBox(
        title = "Financial Statements",
        id = ns("financial_tabs"),
        width = 12,
        tabPanel("Income Statement",
                 fluidRow(
                   box(
                     title = "Income Statement",
                     DTOutput(ns("income_statement")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Revenue vs Costs Trend",
                     plotlyOutput(ns("revenue_costs_trend")),
                     width = 12
                   )
                 )
        ),
        tabPanel("Balance Sheet",
                 fluidRow(
                   box(
                     title = "Balance Sheet",
                     DTOutput(ns("balance_sheet")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Assets vs Liabilities",
                     plotlyOutput(ns("assets_liabilities")),
                     width = 6
                   ),
                   box(
                     title = "Working Capital Trend",
                     plotlyOutput(ns("working_capital")),
                     width = 6
                   )
                 )
        ),
        tabPanel("Cash Flow Statement",
                 fluidRow(
                   box(
                     title = "Cash Flow Statement",
                     DTOutput(ns("cash_flow_statement")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Cash Flow Components",
                     plotlyOutput(ns("cash_flow_components")),
                     width = 12
                   )
                 )
        ),
        tabPanel("Human Capital ROI",
                 fluidRow(
                   box(
                     title = "HC ROI Analysis",
                     plotlyOutput(ns("hc_roi_analysis")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "ROI by Investment Type",
                     plotlyOutput(ns("roi_by_investment")),
                     width = 6
                   ),
                   box(
                     title = "ROI Trend Over Time",
                     plotlyOutput(ns("roi_trend")),
                     width = 6
                   )
                 )
        )
      )
    )
  )
}

# Server Component for Financial Statements Module
financial_statements_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values
    financial_data <- reactiveVal(NULL)
    quarterly_data <- reactiveVal(NULL)
    
    # Generate financial statements
    generate_financials <- function(revenue_per_emp, total_emp, avg_salary, turnover_rate, training_budget, admin_costs) {
      
      # Calculate key metrics
      total_revenue <- revenue_per_emp * total_emp
      total_salary_costs <- avg_salary * total_emp
      turnover_costs <- total_salary_costs * (turnover_rate / 100) * 0.3  # 30% of salary for turnover costs
      
      # Income Statement
      income_statement <- data.frame(
        Item = c("Revenue", "Cost of Goods Sold", "Gross Profit", 
                "Operating Expenses:", "  Salaries and Wages", "  Training and Development",
                "  Administrative Costs", "  Turnover Costs", "  Other Operating Expenses",
                "Total Operating Expenses", "Operating Income", "Interest Expense", "Net Income"),
        Amount = c(total_revenue, total_revenue * 0.6, total_revenue * 0.4,
                  0, total_salary_costs, training_budget, admin_costs, turnover_costs, total_revenue * 0.05,
                  total_salary_costs + training_budget + admin_costs + turnover_costs + (total_revenue * 0.05),
                  (total_revenue * 0.4) - (total_salary_costs + training_budget + admin_costs + turnover_costs + (total_revenue * 0.05)),
                  total_revenue * 0.02, 0),
        Type = c("Revenue", "Expense", "Profit", "Header", "Expense", "Expense", "Expense", "Expense", "Expense", "Total", "Profit", "Expense", "Profit")
      )
      
      # Calculate net income
      operating_income <- income_statement$Amount[income_statement$Item == "Operating Income"]
      interest_expense <- income_statement$Amount[income_statement$Item == "Interest Expense"]
      net_income <- operating_income - interest_expense
      income_statement$Amount[income_statement$Item == "Net Income"] <- net_income
      
      # Balance Sheet
      current_assets <- total_revenue * 0.3  # 30% of revenue as current assets
      fixed_assets <- total_revenue * 0.5    # 50% of revenue as fixed assets
      total_assets <- current_assets + fixed_assets
      
      current_liabilities <- total_revenue * 0.2  # 20% of revenue as current liabilities
      long_term_debt <- total_revenue * 0.3       # 30% of revenue as long-term debt
      total_liabilities <- current_liabilities + long_term_debt
      
      retained_earnings <- net_income * 0.7  # 70% of net income retained
      common_stock <- total_assets - total_liabilities - retained_earnings
      total_equity <- common_stock + retained_earnings
      
      balance_sheet <- data.frame(
        Item = c("ASSETS", "Current Assets:", "  Cash and Cash Equivalents", "  Accounts Receivable", "  Inventory",
                "  Prepaid Expenses", "Total Current Assets", "Fixed Assets:", "  Property, Plant, and Equipment",
                "  Accumulated Depreciation", "  Intangible Assets", "Total Fixed Assets", "TOTAL ASSETS",
                "LIABILITIES AND EQUITY", "Current Liabilities:", "  Accounts Payable", "  Accrued Expenses",
                "  Short-term Debt", "Total Current Liabilities", "Long-term Liabilities:", "  Long-term Debt",
                "  Deferred Tax Liability", "Total Long-term Liabilities", "TOTAL LIABILITIES", "EQUITY:",
                "  Common Stock", "  Retained Earnings", "TOTAL EQUITY", "TOTAL LIABILITIES AND EQUITY"),
        Amount = c(0, 0, current_assets * 0.3, current_assets * 0.4, current_assets * 0.2, current_assets * 0.1,
                  current_assets, 0, fixed_assets * 0.8, -fixed_assets * 0.2, fixed_assets * 0.4, fixed_assets,
                  total_assets, 0, 0, current_liabilities * 0.5, current_liabilities * 0.3, current_liabilities * 0.2,
                  current_liabilities, 0, long_term_debt * 0.8, long_term_debt * 0.2, long_term_debt, total_liabilities,
                  0, common_stock, retained_earnings, total_equity, total_assets),
        Type = c("Header", "Header", "Asset", "Asset", "Asset", "Asset", "Total", "Header", "Asset", "Asset", "Asset", "Total", "Total",
                "Header", "Header", "Liability", "Liability", "Liability", "Total", "Header", "Liability", "Liability", "Total", "Total",
                "Header", "Equity", "Equity", "Total", "Total")
      )
      
      # Cash Flow Statement
      depreciation <- fixed_assets * 0.1  # 10% depreciation
      change_in_receivables <- total_revenue * 0.05  # 5% increase in receivables
      change_in_inventory <- total_revenue * 0.02    # 2% increase in inventory
      change_in_payables <- total_revenue * 0.03     # 3% increase in payables
      
      operating_cash_flow <- net_income + depreciation - change_in_receivables - change_in_inventory + change_in_payables
      investing_cash_flow <- -fixed_assets * 0.15  # 15% of fixed assets for new investments
      financing_cash_flow <- long_term_debt * 0.1 - net_income * 0.3  # New debt minus dividends
      
      net_cash_flow <- operating_cash_flow + investing_cash_flow + financing_cash_flow
      
      cash_flow_statement <- data.frame(
        Item = c("OPERATING ACTIVITIES", "Net Income", "Adjustments to reconcile net income to net cash:",
                "  Depreciation and Amortization", "  Changes in Working Capital:", "    Accounts Receivable",
                "    Inventory", "    Accounts Payable", "Net Cash from Operating Activities",
                "INVESTING ACTIVITIES", "Capital Expenditures", "Net Cash from Investing Activities",
                "FINANCING ACTIVITIES", "Proceeds from Long-term Debt", "Dividends Paid",
                "Net Cash from Financing Activities", "Net Change in Cash", "Beginning Cash Balance", "Ending Cash Balance"),
        Amount = c(0, net_income, 0, depreciation, 0, -change_in_receivables, -change_in_inventory, change_in_payables,
                  operating_cash_flow, 0, investing_cash_flow, investing_cash_flow, 0, long_term_debt * 0.1, -net_income * 0.3,
                  financing_cash_flow, net_cash_flow, current_assets * 0.3, (current_assets * 0.3) + net_cash_flow),
        Type = c("Header", "Cash Flow", "Header", "Cash Flow", "Header", "Cash Flow", "Cash Flow", "Cash Flow", "Total",
                "Header", "Cash Flow", "Total", "Header", "Cash Flow", "Cash Flow", "Total", "Total", "Cash Flow", "Cash Flow")
      )
      
      # Generate quarterly data for trends
      quarters <- 8
      quarterly_data_list <- list()
      
      for (q in 1:quarters) {
        # Add some variation to quarterly data
        growth_factor <- 1 + (q - 1) * 0.02  # 2% growth per quarter
        seasonal_factor <- 1 + 0.1 * sin((q - 1) * pi / 2)  # Seasonal variation
        
        q_revenue <- total_revenue * growth_factor * seasonal_factor
        q_costs <- (total_salary_costs + training_budget + admin_costs + turnover_costs) * growth_factor
        q_net_income <- q_revenue * 0.15  # 15% net margin
        
        quarterly_data_list[[q]] <- data.frame(
          Quarter = q,
          Revenue = q_revenue,
          Costs = q_costs,
          Net_Income = q_net_income,
          HC_Investment = (total_salary_costs + training_budget) * growth_factor,
          HC_ROI = (q_net_income / ((total_salary_costs + training_budget) * growth_factor)) * 100
        )
      }
      
      quarterly_df <- do.call(rbind, quarterly_data_list)
      
      return(list(
        income_statement = income_statement,
        balance_sheet = balance_sheet,
        cash_flow_statement = cash_flow_statement,
        quarterly_data = quarterly_df,
        summary = list(
          total_revenue = total_revenue,
          total_costs = total_salary_costs + training_budget + admin_costs + turnover_costs + (total_revenue * 0.05),
          net_income = net_income,
          hc_roi = (net_income / (total_salary_costs + training_budget)) * 100
        )
      ))
    }
    
    # Generate financial data
    observeEvent(input$generate_financials, {
      financials <- generate_financials(
        input$revenue_per_employee,
        input$total_employees,
        input$avg_salary,
        input$turnover_rate,
        input$training_budget,
        input$admin_costs
      )
      
      financial_data(financials)
      quarterly_data(financials$quarterly_data)
    })
    
    # Outputs
    output$total_revenue <- renderValueBox({
      req(financial_data())
      valueBox(
        paste0("$", format(round(financial_data()$summary$total_revenue), big.mark = ",")),
        "Total Revenue",
        color = "green"
      )
    })
    
    output$total_costs <- renderValueBox({
      req(financial_data())
      valueBox(
        paste0("$", format(round(financial_data()$summary$total_costs), big.mark = ",")),
        "Total Costs",
        color = "red"
      )
    })
    
    output$net_income <- renderValueBox({
      req(financial_data())
      valueBox(
        paste0("$", format(round(financial_data()$summary$net_income), big.mark = ",")),
        "Net Income",
        color = if(financial_data()$summary$net_income > 0) "green" else "red"
      )
    })
    
    output$hc_roi <- renderValueBox({
      req(financial_data())
      valueBox(
        paste0(round(financial_data()$summary$hc_roi, 1), "%"),
        "Human Capital ROI",
        color = if(financial_data()$summary$hc_roi > 100) "green" else if(financial_data()$summary$hc_roi > 50) "yellow" else "red"
      )
    })
    
    output$income_statement <- renderDT({
      req(financial_data())
      datatable(financial_data()$income_statement %>%
                  mutate(Amount = ifelse(Type == "Header", "", paste0("$", format(round(Amount), big.mark = ",")))) %>%
                  select(Item, Amount),
                options = list(pageLength = 15, scrollX = TRUE),
                rownames = FALSE)
    })
    
    output$revenue_costs_trend <- renderPlotly({
      req(quarterly_data())
      plot_ly(quarterly_data(), x = ~Quarter) %>%
        add_trace(y = ~Revenue, type = 'scatter', mode = 'lines+markers', name = 'Revenue',
                 line = list(color = '#2E86AB', width = 3),
                 marker = list(size = 8, color = '#2E86AB')) %>%
        add_trace(y = ~Costs, type = 'scatter', mode = 'lines+markers', name = 'Costs',
                 line = list(color = '#A23B72', width = 3),
                 marker = list(size = 8, color = '#A23B72')) %>%
        layout(title = "Revenue vs Costs Trend",
               xaxis = list(title = "Quarter"),
               yaxis = list(title = "Amount ($)"))
    })
    
    output$balance_sheet <- renderDT({
      req(financial_data())
      datatable(financial_data()$balance_sheet %>%
                  mutate(Amount = ifelse(Type == "Header", "", paste0("$", format(round(Amount), big.mark = ",")))) %>%
                  select(Item, Amount),
                options = list(pageLength = 20, scrollX = TRUE),
                rownames = FALSE)
    })
    
    output$assets_liabilities <- renderPlotly({
      req(financial_data())
      bs <- financial_data()$balance_sheet
      
      assets <- bs$Amount[bs$Item == "TOTAL ASSETS"]
      liabilities <- bs$Amount[bs$Item == "TOTAL LIABILITIES"]
      equity <- bs$Amount[bs$Item == "TOTAL EQUITY"]
      
      plot_data <- data.frame(
        Category = c("Assets", "Liabilities", "Equity"),
        Amount = c(assets, liabilities, equity)
      )
      
      plot_ly(plot_data, labels = ~Category, values = ~Amount, type = 'pie',
              marker = list(colors = c('#2E86AB', '#A23B72', '#F18F01'))) %>%
        layout(title = "Assets vs Liabilities vs Equity")
    })
    
    output$working_capital <- renderPlotly({
      req(quarterly_data())
      # Calculate working capital (simplified)
      working_capital <- quarterly_data()$Revenue * 0.1  # 10% of revenue as working capital
      
      plot_ly(data.frame(Quarter = quarterly_data()$Quarter, Working_Capital = working_capital),
              x = ~Quarter, y = ~Working_Capital, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#4ECDC4', width = 3),
              marker = list(size = 8, color = '#4ECDC4')) %>%
        layout(title = "Working Capital Trend",
               xaxis = list(title = "Quarter"),
               yaxis = list(title = "Working Capital ($)"))
    })
    
    output$cash_flow_statement <- renderDT({
      req(financial_data())
      datatable(financial_data()$cash_flow_statement %>%
                  mutate(Amount = ifelse(Type == "Header", "", paste0("$", format(round(Amount), big.mark = ",")))) %>%
                  select(Item, Amount),
                options = list(pageLength = 20, scrollX = TRUE),
                rownames = FALSE)
    })
    
    output$cash_flow_components <- renderPlotly({
      req(financial_data())
      cfs <- financial_data()$cash_flow_statement
      
      operating <- cfs$Amount[cfs$Item == "Net Cash from Operating Activities"]
      investing <- cfs$Amount[cfs$Item == "Net Cash from Investing Activities"]
      financing <- cfs$Amount[cfs$Item == "Net Cash from Financing Activities"]
      
      plot_data <- data.frame(
        Component = c("Operating", "Investing", "Financing"),
        Amount = c(operating, investing, financing)
      )
      
      plot_ly(plot_data, x = ~Component, y = ~Amount, type = 'bar',
              marker = list(color = c('#2E86AB', '#A23B72', '#F18F01'))) %>%
        layout(title = "Cash Flow Components",
               xaxis = list(title = "Cash Flow Component"),
               yaxis = list(title = "Amount ($)"))
    })
    
    output$hc_roi_analysis <- renderPlotly({
      req(quarterly_data())
      plot_ly(quarterly_data(), x = ~Quarter, y = ~HC_ROI, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#2E86AB', width = 3),
              marker = list(size = 8, color = '#2E86AB')) %>%
        layout(title = "Human Capital ROI Over Time",
               xaxis = list(title = "Quarter"),
               yaxis = list(title = "HC ROI (%)"))
    })
    
    output$roi_by_investment <- renderPlotly({
      req(financial_data())
      # Calculate ROI by investment type
      salary_roi <- (financial_data()$summary$net_income / financial_data()$summary$total_costs) * 100
      training_roi <- (financial_data()$summary$net_income / input$training_budget) * 100
      
      plot_data <- data.frame(
        Investment_Type = c("Salary Investment", "Training Investment"),
        ROI = c(salary_roi, training_roi)
      )
      
      plot_ly(plot_data, x = ~Investment_Type, y = ~ROI, type = 'bar',
              marker = list(color = c('#2E86AB', '#A23B72'))) %>%
        layout(title = "ROI by Investment Type",
               xaxis = list(title = "Investment Type"),
               yaxis = list(title = "ROI (%)"))
    })
    
    output$roi_trend <- renderPlotly({
      req(quarterly_data())
      plot_ly(quarterly_data(), x = ~Quarter, y = ~HC_ROI, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#F18F01', width = 3),
              marker = list(size = 8, color = '#F18F01')) %>%
        layout(title = "ROI Trend Over Time",
               xaxis = list(title = "Quarter"),
               yaxis = list(title = "ROI (%)"))
    })
    
    # Return reactive values for use in main app
    list(
      financial_data = financial_data,
      quarterly_data = quarterly_data
    )
  })
} 