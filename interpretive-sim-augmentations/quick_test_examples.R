# Quick Test: Verify Examples from Teaching Materials
# This script tests specific examples from your Excel files and PowerPoint presentations

library(dplyr)

cat("=== Quick Test: Teaching Materials Examples ===\n\n")

# Test 1: Turnover Costing Example
cat("1. Testing Turnover Costing Example\n")
cat("Reference: Costing Turnover.xlsx\n")

# Example parameters (adjust these to match your specific example)
turnover_test <- function() {
  total_employees <- 100
  turnover_rate <- 15 # 15%
  avg_hourly_wage <- 25
  hr_specialist_wage <- 32.31
  exit_interview_hours <- 1
  admin_hours_per_hire <- 5
  recruitment_cost <- 350
  training_cost_per_hire <- 500
  unemployment_tax_per_employee <- 990
  days_to_productivity <- 30
  
  # Calculate
  employees_turning_over <- total_employees * (turnover_rate / 100)
  
  # Separation costs
  exit_interview_cost <- employees_turning_over * exit_interview_hours * hr_specialist_wage
  admin_cost <- employees_turning_over * hr_specialist_wage
  unemployment_tax_cost <- employees_turning_over * unemployment_tax_per_employee
  separation_costs <- exit_interview_cost + admin_cost + unemployment_tax_cost
  
  # Replacement costs
  recruitment_cost_total <- employees_turning_over * recruitment_cost
  pre_employment_admin_cost <- employees_turning_over * admin_hours_per_hire * hr_specialist_wage
  interview_cost <- employees_turning_over * 3 * hr_specialist_wage
  replacement_costs <- recruitment_cost_total + pre_employment_admin_cost + interview_cost
  
  # Training costs
  training_costs <- employees_turning_over * training_cost_per_hire
  
  # Lost productivity
  working_hours_per_day <- 8
  lost_productivity_cost <- employees_turning_over * avg_hourly_wage * days_to_productivity * working_hours_per_day
  
  # Total
  total_turnover_cost <- separation_costs + replacement_costs + training_costs + lost_productivity_cost
  cost_per_employee <- total_turnover_cost / total_employees
  
  cat("   Employees turning over:", employees_turning_over, "\n")
  cat("   Separation costs: $", format(round(separation_costs), big.mark = ","), "\n")
  cat("   Replacement costs: $", format(round(replacement_costs), big.mark = ","), "\n")
  cat("   Training costs: $", format(round(training_costs), big.mark = ","), "\n")
  cat("   Lost productivity: $", format(round(lost_productivity_cost), big.mark = ","), "\n")
  cat("   Total turnover cost: $", format(round(total_turnover_cost), big.mark = ","), "\n")
  cat("   Cost per employee: $", format(round(cost_per_employee), big.mark = ","), "\n\n")
  
  return(list(
    total_cost = total_turnover_cost,
    cost_per_employee = cost_per_employee,
    breakdown = data.frame(
      Component = c("Separation", "Replacement", "Training", "Lost Productivity"),
      Cost = c(separation_costs, replacement_costs, training_costs, lost_productivity_cost)
    )
  ))
}

turnover_results <- turnover_test()

# Test 2: Absenteeism Costing Example
cat("2. Testing Absenteeism Costing Example\n")
cat("Reference: Absenteeism Costing Calculator-2.xlsx\n")

absenteeism_test <- function() {
  total_employees <- 100
  hours_lost <- 8820
  weighted_avg_hourly_wage <- 25.63
  benefits_percentage <- 0.39
  supervisor_hourly_wage <- 31.79
  supervisor_hours_per_week <- 3.4
  num_supervisors <- 10
  substitute_employee_costs <- 38500
  productivity_loss <- 40000
  hours_per_week <- 40
  weeks_per_year <- 49
  working_days_per_year <- 245
  
  # Step 1: Absenteeism Rate
  total_scheduled_hours <- total_employees * hours_per_week * weeks_per_year
  absenteeism_rate <- (hours_lost / total_scheduled_hours) * 100
  
  # Step 2-4: Compensation
  average_annual_salary <- weighted_avg_hourly_wage * 1960
  benefits_per_year <- average_annual_salary * benefits_percentage
  benefits_per_week <- benefits_per_year / weeks_per_year
  benefits_per_hour <- round(benefits_per_week / hours_per_week, 1)
  total_compensation_per_hour <- weighted_avg_hourly_wage + benefits_per_hour
  total_compensation_lost <- hours_lost * total_compensation_per_hour
  
  # Step 6-8: Supervisor
  supervisor_hours_lost <- (supervisor_hours_per_week / 5) * num_supervisors * working_days_per_year
  supervisor_benefits <- supervisor_hourly_wage * benefits_percentage
  supervisor_total_compensation <- round(supervisor_hourly_wage + supervisor_benefits, 2)
  total_supervisor_salary_lost <- round(supervisor_hours_lost * supervisor_total_compensation, 2)
  
  # Step 11: Total
  total_absenteeism_cost <- round(total_compensation_lost + total_supervisor_salary_lost + substitute_employee_costs + productivity_loss, 2)
  cost_per_employee <- total_absenteeism_cost / total_employees
  
  cat("   Absenteeism rate:", round(absenteeism_rate, 2), "%\n")
  cat("   Total compensation lost: $", format(round(total_compensation_lost), big.mark = ","), "\n")
  cat("   Supervisor salary lost: $", format(round(total_supervisor_salary_lost), big.mark = ","), "\n")
  cat("   Substitute employee costs: $", format(round(substitute_employee_costs), big.mark = ","), "\n")
  cat("   Productivity loss: $", format(round(productivity_loss), big.mark = ","), "\n")
  cat("   Total absenteeism cost: $", format(round(total_absenteeism_cost), big.mark = ","), "\n")
  cat("   Cost per employee: $", format(round(cost_per_employee), big.mark = ","), "\n\n")
  
  return(list(
    total_cost = total_absenteeism_cost,
    cost_per_employee = cost_per_employee,
    absenteeism_rate = absenteeism_rate,
    breakdown = data.frame(
      Component = c("Compensation Lost", "Supervisor Salary", "Substitute Costs", "Productivity Loss"),
      Cost = c(total_compensation_lost, total_supervisor_salary_lost, substitute_employee_costs, productivity_loss)
    )
  ))
}

absenteeism_results <- absenteeism_test()

# Test 3: Human Capital ROI Example
cat("3. Testing Human Capital ROI Example\n")
cat("Reference: Human Capital Calculations.xlsx\n")

roi_test <- function() {
  total_employees <- 100
  revenue_per_employee <- 150000
  total_hc_costs <- turnover_results$total_cost + absenteeism_results$total_cost
  
  # Calculate ROI
  total_revenue <- total_employees * revenue_per_employee
  hc_roi <- ((total_revenue - total_hc_costs) / total_hc_costs) * 100
  
  cat("   Total revenue: $", format(round(total_revenue), big.mark = ","), "\n")
  cat("   Total HC costs: $", format(round(total_hc_costs), big.mark = ","), "\n")
  cat("   Net return: $", format(round(total_revenue - total_hc_costs), big.mark = ","), "\n")
  cat("   Human Capital ROI: ", round(hc_roi, 1), "%\n\n")
  
  return(list(
    hc_roi = hc_roi,
    total_hc_investment = total_hc_costs,
    total_hc_return = total_revenue,
    net_return = total_revenue - total_hc_costs
  ))
}

roi_results <- roi_test()

# Summary
cat("=== Summary ===\n")
cat("Turnover cost per employee: $", format(round(turnover_results$cost_per_employee), big.mark = ","), "\n")
cat("Absenteeism cost per employee: $", format(round(absenteeism_results$cost_per_employee), big.mark = ","), "\n")
cat("Total HC cost per employee: $", format(round(turnover_results$cost_per_employee + absenteeism_results$cost_per_employee), big.mark = ","), "\n")
cat("Human Capital ROI: ", round(roi_results$hc_roi, 1), "%\n\n")

# Instructions for App Testing
cat("=== Next Steps for App Testing ===\n")
cat("1. Launch the app: Rscript launch_enhanced_app.R\n")
cat("2. Navigate to 'Human Capital ROI' tab\n")
cat("3. Input the same parameters as above\n")
cat("4. Compare results with this script output\n")
cat("5. Verify calculations match within 1% tolerance\n\n")

cat("=== Expected App Results ===\n")
cat("Turnover Calculator should show:\n")
cat("- Total turnover cost: ~$", format(round(turnover_results$total_cost), big.mark = ","), "\n")
cat("- Cost per employee: ~$", format(round(turnover_results$cost_per_employee), big.mark = ","), "\n\n")

cat("Absenteeism Calculator should show:\n")
cat("- Absenteeism rate: ~", round(absenteeism_results$absenteeism_rate, 2), "%\n")
cat("- Total absenteeism cost: ~$", format(round(absenteeism_results$total_cost), big.mark = ","), "\n")
cat("- Cost per employee: ~$", format(round(absenteeism_results$cost_per_employee), big.mark = ","), "\n\n")

cat("ROI Calculator should show:\n")
cat("- Human Capital ROI: ~", round(roi_results$hc_roi, 1), "%\n")
cat("- Total HC Investment: ~$", format(round(roi_results$total_hc_investment), big.mark = ","), "\n")
cat("- Total HC Return: ~$", format(round(roi_results$total_hc_return), big.mark = ","), "\n\n")

cat("=== Test Completed ===\n")
cat("Compare these results with your teaching materials examples.\n")
cat("If results don't match, check the specific parameters used in your Excel files.\n") 