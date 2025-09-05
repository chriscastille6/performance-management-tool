# Simulation-Based HCROI Example
# This example uses actual HRIS simulator data to create realistic HCROI scenarios

library(dplyr)
library(stringr)

# Function to generate simulation-based HCROI example
generate_simulation_based_example <- function() {
  
  # Simulate realistic HRIS data (similar to what the simulator generates)
  set.seed(123) # For reproducible results
  
  # Company parameters
  company_name <- "TechFlow Solutions"
  industry <- "Technology Services"
  total_employees <- 150
  avg_salary <- 75000
  
  # Generate employee data similar to HRIS simulator
  departments <- c("Engineering", "Sales", "Marketing", "HR", "Finance", "IT", "Operations", "Customer Success")
  levels <- c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")
  
  # Generate realistic employee data
  employee_data <- data.frame(
    employee_id = paste0("EMP", str_pad(1:total_employees, 3, pad = "0")),
    department = sample(departments, total_employees, replace = TRUE, 
                       prob = c(0.35, 0.20, 0.10, 0.05, 0.05, 0.10, 0.10, 0.05)),
    level = sample(levels, total_employees, replace = TRUE, 
                  prob = c(0.40, 0.30, 0.15, 0.10, 0.04, 0.01)),
    salary = rnorm(total_employees, avg_salary, avg_salary * 0.25),
    performance_rating = rnorm(total_employees, 3.6, 0.7),
    absenteeism_days = rpois(total_employees, 8), # Average 8 days per year
    hire_date = sample(seq(as.Date("2019-01-01"), as.Date("2023-12-31"), by = "day"), total_employees),
    status = "Active"
  )
  
  # Adjust salary by level
  level_multipliers <- c(Entry = 0.7, Intermediate = 1.0, Senior = 1.4, 
                        Manager = 1.8, Director = 2.3, Executive = 3.5)
  employee_data$salary <- employee_data$salary * level_multipliers[employee_data$level]
  
  # Calculate turnover data
  turnover_rate <- 0.18 # 18% annual turnover
  turnover_count <- round(total_employees * turnover_rate)
  turnover_employees <- sample(1:total_employees, turnover_count)
  
  # Generate turnover reasons
  turnover_reasons <- c("Better opportunity elsewhere", "Career advancement", "Relocation", 
                       "Family reasons", "Performance issues", "Restructuring")
  
  turnover_data <- data.frame(
    employee_id = employee_data$employee_id[turnover_employees],
    department = employee_data$department[turnover_employees],
    level = employee_data$level[turnover_employees],
    salary = employee_data$salary[turnover_employees],
    separation_date = sample(seq(as.Date("2023-01-01"), as.Date("2024-12-31"), by = "day"), turnover_count),
    reason = sample(turnover_reasons, turnover_count, replace = TRUE, 
                   prob = c(0.35, 0.25, 0.15, 0.10, 0.10, 0.05))
  )
  
  # Calculate key metrics from simulation data
  avg_salary_actual <- mean(employee_data$salary)
  total_payroll <- sum(employee_data$salary)
  avg_absenteeism_days <- mean(employee_data$absenteeism_days)
  avg_performance <- mean(employee_data$performance_rating)
  
  # Calculate turnover costs based on simulation data
  turnover_costs <- turnover_data %>%
    mutate(
      # Cost components based on actual salaries
      separation_costs = salary * 0.15, # 15% of salary for separation costs
      replacement_costs = salary * 0.25, # 25% of salary for recruitment
      training_costs = salary * 0.20, # 20% of salary for training
      productivity_loss = salary * 0.30, # 30% of salary for lost productivity
      total_turnover_cost = separation_costs + replacement_costs + training_costs + productivity_loss
    )
  
  total_turnover_cost <- sum(turnover_costs$total_turnover_cost)
  
  # Calculate absenteeism costs
  daily_salary_cost <- total_payroll / 250 # Assuming 250 working days
  total_absenteeism_days <- sum(employee_data$absenteeism_days)
  absenteeism_cost <- total_absenteeism_days * daily_salary_cost * 0.6 # 60% productivity loss
  
  # Calculate HCROI parameters
  total_hc_investment <- total_payroll + total_turnover_cost + absenteeism_cost
  total_hc_return <- total_payroll * 1.2 # Assuming 20% return on human capital
  hcroi <- (total_hc_return - total_hc_investment) / total_hc_investment * 100
  
  # Create the narrative example
  example <- list(
    company_name = company_name,
    industry = industry,
    total_employees = total_employees,
    avg_salary = round(avg_salary_actual, 0),
    total_payroll = round(total_payroll, 0),
    turnover_rate = turnover_rate * 100,
    turnover_count = turnover_count,
    total_turnover_cost = round(total_turnover_cost, 0),
    avg_absenteeism_days = round(avg_absenteeism_days, 1),
    absenteeism_cost = round(absenteeism_cost, 0),
    total_hc_investment = round(total_hc_investment, 0),
    total_hc_return = round(total_hc_return, 0),
    hcroi = round(hcroi, 2),
    
    # Detailed breakdowns
    employee_data = employee_data,
    turnover_data = turnover_data,
    turnover_costs = turnover_costs,
    
    # Narrative components
    background = paste0(
      company_name, " is a growing ", industry, " company with ", total_employees, 
      " employees. The company has been experiencing ", turnover_rate * 100, 
      "% annual turnover and an average of ", round(avg_absenteeism_days, 1), 
      " absenteeism days per employee. With an average salary of $", 
      format(avg_salary_actual, big.mark = ","), ", the company needs to understand the true cost of human capital."
    ),
    
    turnover_analysis = paste0(
      "Based on the simulation data, ", turnover_count, " employees left the company in the past year. ",
      "The total turnover cost is $", format(total_turnover_cost, big.mark = ","), 
      ", which includes separation costs, replacement costs, training costs, and productivity losses. ",
      "The average cost per turnover is $", format(total_turnover_cost/turnover_count, big.mark = ","), "."
    ),
    
    absenteeism_analysis = paste0(
      "Employee absenteeism resulted in ", total_absenteeism_days, " lost work days, ",
      "costing the company $", format(absenteeism_cost, big.mark = ","), 
      " in lost productivity. This represents ", round(absenteeism_cost/total_payroll*100, 1), 
      "% of the total payroll cost."
    ),
    
    hcroi_analysis = paste0(
      "The total human capital investment is $", format(total_hc_investment, big.mark = ","), 
      ", including payroll, turnover costs, and absenteeism costs. ",
      "With a total return of $", format(total_hc_return, big.mark = ","), 
      ", the HCROI is ", hcroi, "%. This indicates that for every dollar invested in human capital, ",
      "the company generates $", round((100 + hcroi)/100, 2), " in return."
    ),
    
    key_insights = c(
      paste0("Turnover costs represent ", round(total_turnover_cost/total_hc_investment*100, 1), "% of total HC investment"),
      paste0("Absenteeism costs represent ", round(absenteeism_cost/total_hc_investment*100, 1), "% of total HC investment"),
      paste0("The average cost per turnover is $", format(total_turnover_cost/turnover_count, big.mark = ",")),
      paste0("Reducing turnover by 1% would save $", format(total_turnover_cost * 0.01, big.mark = ",")),
      paste0("Reducing absenteeism by 1 day per employee would save $", format(daily_salary_cost * total_employees * 0.6, big.mark = ","))
    ),
    
    learning_objectives = c(
      "Understand how simulation data can be used for HCROI calculations",
      "Analyze the relationship between turnover costs and employee salaries",
      "Calculate the impact of absenteeism on human capital costs",
      "Evaluate the return on investment in human capital",
      "Identify cost-saving opportunities through turnover and absenteeism reduction"
    )
  )
  
  return(example)
}

# Function to apply simulation-based example to HCROI module
apply_simulation_example <- function(example) {
  # This function would be called from the HCROI module to apply the example data
  list(
    # Turnover parameters
    turnover_rate = example$turnover_rate,
    avg_salary = example$avg_salary,
    total_employees = example$total_employees,
    
    # Turnover cost parameters (based on simulation calculations)
    separation_cost_pct = 15,
    replacement_cost_pct = 25,
    training_cost_pct = 20,
    productivity_loss_pct = 30,
    
    # Absenteeism parameters
    absenteeism_days = example$avg_absenteeism_days,
    productivity_loss_absenteeism = 60,
    
    # HCROI parameters
    hc_return_rate = 20,
    
    # Narrative
    company_name = example$company_name,
    industry = example$industry,
    background = example$background,
    turnover_analysis = example$turnover_analysis,
    absenteeism_analysis = example$absenteeism_analysis,
    hcroi_analysis = example$hcroi_analysis,
    key_insights = example$key_insights,
    learning_objectives = example$learning_objectives
  )
}

# Example usage and testing
if (FALSE) { # Set to TRUE to test
  # Generate the simulation-based example
  sim_example <- generate_simulation_based_example()
  
  # Print key results
  cat("=== Simulation-Based HCROI Example ===\n")
  cat("Company:", sim_example$company_name, "\n")
  cat("Industry:", sim_example$industry, "\n")
  cat("Total Employees:", sim_example$total_employees, "\n")
  cat("Average Salary: $", format(sim_example$avg_salary, big.mark = ","), "\n")
  cat("Turnover Rate:", sim_example$turnover_rate, "%\n")
  cat("Total Turnover Cost: $", format(sim_example$total_turnover_cost, big.mark = ","), "\n")
  cat("Absenteeism Cost: $", format(sim_example$absenteeism_cost, big.mark = ","), "\n")
  cat("HCROI:", sim_example$hcroi, "%\n\n")
  
  cat("=== Key Insights ===\n")
  for (insight in sim_example$key_insights) {
    cat("•", insight, "\n")
  }
  
  cat("\n=== Learning Objectives ===\n")
  for (objective in sim_example$learning_objectives) {
    cat("•", objective, "\n")
  }
} 