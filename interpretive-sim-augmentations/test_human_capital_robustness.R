# Human Capital Robustness Test
# Tests turnover costs, absenteeism costs, and HC ROI calculations

library(shiny)
library(dplyr)
library(plotly)
library(DT)
library(shinydashboard)

# Source the modules
source("modules/hc_roi/enhanced_hc_roi_module.R")

# Test scenarios
test_scenarios <- list(
  
  # Scenario 1: Normal operations
  normal = list(
    name = "Normal Operations",
    turnover = list(
      total_employees = 500,
      turnover_rate = 15,
      hr_specialist_wage = 30,
      weighted_avg_pay = 25,
      separation_pay_weeks = 2,
      job_availability_fees = 500,
      job_availability_hours = 4,
      pre_employment_admin_hours = 2,
      candidates_per_position = 3,
      test_materials_cost = 50,
      test_scoring_cost = 25,
      drug_test_cost = 75,
      travel_per_candidate = 200,
      moving_per_hire = 1000,
      post_employment_hours = 1,
      medical_examiner_rate = 50,
      medical_supplies_cost = 25,
      literature_cost = 25,
      orientation_hours = 8,
      training_hours = 40,
      performance_difference = 5000
    ),
    absenteeism = list(
      total_employees = 500,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 20000,
      weighted_avg_hourly_wage = 25,
      benefits_percentage = 0.30,
      supervisor_hours_per_week = 5,
      num_supervisors = 25,
      working_days_per_year = 260,
      supervisor_hourly_wage = 35,
      substitute_hourly_wage = 20,
      productivity_loss_percentage = 0.15
    ),
    hcroi = list(
      total_revenue = 100000000,
      total_expenses = 80000000,
      payroll_benefits = 24000000,
      contingent_costs = 3750000,
      total_employees = 500,
      contingent_ftes = 100,
      absence_costs = 200000,
      turnover_costs = 3600000
    )
  ),
  
  # Scenario 2: High turnover
  high_turnover = list(
    name = "High Turnover Scenario",
    turnover = list(
      total_employees = 1000,
      turnover_rate = 30,
      hr_specialist_wage = 35,
      weighted_avg_pay = 30,
      separation_pay_weeks = 4,
      job_availability_fees = 750,
      job_availability_hours = 6,
      pre_employment_admin_hours = 3,
      candidates_per_position = 5,
      test_materials_cost = 75,
      test_scoring_cost = 35,
      drug_test_cost = 100,
      travel_per_candidate = 300,
      moving_per_hire = 1500,
      post_employment_hours = 2,
      medical_examiner_rate = 60,
      medical_supplies_cost = 35,
      literature_cost = 35,
      orientation_hours = 12,
      training_hours = 60,
      performance_difference = 8000
    ),
    absenteeism = list(
      total_employees = 1000,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 40000,
      weighted_avg_hourly_wage = 30,
      benefits_percentage = 0.35,
      supervisor_hours_per_week = 6,
      num_supervisors = 50,
      working_days_per_year = 260,
      supervisor_hourly_wage = 40,
      substitute_hourly_wage = 25,
      productivity_loss_percentage = 0.20
    ),
    hcroi = list(
      total_revenue = 200000000,
      total_expenses = 160000000,
      payroll_benefits = 48000000,
      contingent_costs = 7500000,
      total_employees = 1000,
      contingent_ftes = 200,
      absence_costs = 400000,
      turnover_costs = 7200000
    )
  ),
  
  # Scenario 3: Low turnover, high absenteeism
  low_turnover_high_absenteeism = list(
    name = "Low Turnover, High Absenteeism",
    turnover = list(
      total_employees = 200,
      turnover_rate = 5,
      hr_specialist_wage = 25,
      weighted_avg_pay = 20,
      separation_pay_weeks = 1,
      job_availability_fees = 300,
      job_availability_hours = 2,
      pre_employment_admin_hours = 1,
      candidates_per_position = 2,
      test_materials_cost = 30,
      test_scoring_cost = 15,
      drug_test_cost = 50,
      travel_per_candidate = 100,
      moving_per_hire = 500,
      post_employment_hours = 0.5,
      medical_examiner_rate = 40,
      medical_supplies_cost = 15,
      literature_cost = 15,
      orientation_hours = 4,
      training_hours = 20,
      performance_difference = 2000
    ),
    absenteeism = list(
      total_employees = 200,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 15000,
      weighted_avg_hourly_wage = 20,
      benefits_percentage = 0.25,
      supervisor_hours_per_week = 8,
      num_supervisors = 10,
      working_days_per_year = 260,
      supervisor_hourly_wage = 30,
      substitute_hourly_wage = 15,
      productivity_loss_percentage = 0.25
    ),
    hcroi = list(
      total_revenue = 40000000,
      total_expenses = 32000000,
      payroll_benefits = 9600000,
      contingent_costs = 1500000,
      total_employees = 200,
      contingent_ftes = 40,
      absence_costs = 150000,
      turnover_costs = 720000
    )
  ),
  
  # Scenario 4: Functional turnover (negative performance difference)
  functional_turnover = list(
    name = "Functional Turnover (Negative Performance Difference)",
    turnover = list(
      total_employees = 300,
      turnover_rate = 12,
      hr_specialist_wage = 28,
      weighted_avg_pay = 22,
      separation_pay_weeks = 1.5,
      job_availability_fees = 400,
      job_availability_hours = 3,
      pre_employment_admin_hours = 1.5,
      candidates_per_position = 2.5,
      test_materials_cost = 40,
      test_scoring_cost = 20,
      drug_test_cost = 60,
      travel_per_candidate = 150,
      moving_per_hire = 750,
      post_employment_hours = 1,
      medical_examiner_rate = 45,
      medical_supplies_cost = 20,
      literature_cost = 20,
      orientation_hours = 6,
      training_hours = 30,
      performance_difference = -3000  # Negative value for functional turnover
    ),
    absenteeism = list(
      total_employees = 300,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 12000,
      weighted_avg_hourly_wage = 22,
      benefits_percentage = 0.28,
      supervisor_hours_per_week = 4,
      num_supervisors = 15,
      working_days_per_year = 260,
      supervisor_hourly_wage = 32,
      substitute_hourly_wage = 18,
      productivity_loss_percentage = 0.12
    ),
    hcroi = list(
      total_revenue = 60000000,
      total_expenses = 48000000,
      payroll_benefits = 14400000,
      contingent_costs = 2250000,
      total_employees = 300,
      contingent_ftes = 60,
      absence_costs = 120000,
      turnover_costs = 1080000
    )
  ),
  
  # Scenario 5: Edge cases - very small organization
  small_org = list(
    name = "Small Organization (Edge Case)",
    turnover = list(
      total_employees = 10,
      turnover_rate = 20,
      hr_specialist_wage = 20,
      weighted_avg_pay = 15,
      separation_pay_weeks = 1,
      job_availability_fees = 200,
      job_availability_hours = 1,
      pre_employment_admin_hours = 0.5,
      candidates_per_position = 1,
      test_materials_cost = 20,
      test_scoring_cost = 10,
      drug_test_cost = 30,
      travel_per_candidate = 50,
      moving_per_hire = 200,
      post_employment_hours = 0.25,
      medical_examiner_rate = 30,
      medical_supplies_cost = 10,
      literature_cost = 10,
      orientation_hours = 2,
      training_hours = 10,
      performance_difference = 500
    ),
    absenteeism = list(
      total_employees = 10,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 500,
      weighted_avg_hourly_wage = 15,
      benefits_percentage = 0.20,
      supervisor_hours_per_week = 2,
      num_supervisors = 1,
      working_days_per_year = 260,
      supervisor_hourly_wage = 25,
      substitute_hourly_wage = 12,
      productivity_loss_percentage = 0.10
    ),
    hcroi = list(
      total_revenue = 2000000,
      total_expenses = 1600000,
      payroll_benefits = 480000,
      contingent_costs = 75000,
      total_employees = 10,
      contingent_ftes = 2,
      absence_costs = 5000,
      turnover_costs = 24000
    )
  ),
  
  # Scenario 6: Edge cases - very large organization
  large_org = list(
    name = "Large Organization (Edge Case)",
    turnover = list(
      total_employees = 10000,
      turnover_rate = 8,
      hr_specialist_wage = 45,
      weighted_avg_pay = 35,
      separation_pay_weeks = 3,
      job_availability_fees = 1000,
      job_availability_hours = 8,
      pre_employment_admin_hours = 4,
      candidates_per_position = 8,
      test_materials_cost = 100,
      test_scoring_cost = 50,
      drug_test_cost = 150,
      travel_per_candidate = 500,
      moving_per_hire = 2500,
      post_employment_hours = 3,
      medical_examiner_rate = 80,
      medical_supplies_cost = 50,
      literature_cost = 50,
      orientation_hours = 16,
      training_hours = 80,
      performance_difference = 15000
    ),
    absenteeism = list(
      total_employees = 10000,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 300000,
      weighted_avg_hourly_wage = 35,
      benefits_percentage = 0.40,
      supervisor_hours_per_week = 10,
      num_supervisors = 500,
      working_days_per_year = 260,
      supervisor_hourly_wage = 50,
      substitute_hourly_wage = 30,
      productivity_loss_percentage = 0.30
    ),
    hcroi = list(
      total_revenue = 2000000000,
      total_expenses = 1600000000,
      payroll_benefits = 480000000,
      contingent_costs = 75000000,
      total_employees = 10000,
      contingent_ftes = 2000,
      absence_costs = 3000000,
      turnover_costs = 72000000
    )
  )
)

# Function to run a single test scenario
run_test_scenario <- function(scenario) {
  cat("\n" , "=", 60, "\n")
  cat("Testing Scenario:", scenario$name, "\n")
  cat("=", 60, "\n")
  
  # Test turnover costs
  cat("\n--- Turnover Cost Test ---\n")
  turnover_result <- tryCatch({
    # Simulate the turnover calculation
    input <- scenario$turnover
    employees_turning_over <- input$total_employees * (input$turnover_rate / 100)
    
    # Calculate components
    exit_interview_costs <- employees_turning_over * (1.75 * input$hr_specialist_wage)
    administrative_costs <- employees_turning_over * input$hr_specialist_wage
    separation_pay <- employees_turning_over * (input$separation_pay_weeks * 40 * input$weighted_avg_pay)
    unemployment_tax <- employees_turning_over * 500  # Simplified
    
    total_separation_costs <- exit_interview_costs + administrative_costs + separation_pay + unemployment_tax
    
    # Replacement costs (simplified)
    replacement_costs <- employees_turning_over * (
      input$job_availability_fees + 
      input$job_availability_hours * input$hr_specialist_wage +
      input$pre_employment_admin_hours * input$hr_specialist_wage +
      input$candidates_per_position * input$hr_specialist_wage +
      input$test_materials_cost + input$test_scoring_cost + input$drug_test_cost +
      input$travel_per_candidate + input$moving_per_hire +
      input$post_employment_hours * input$hr_specialist_wage +
      input$medical_examiner_rate + input$medical_supplies_cost
    )
    
    # Training costs
    training_costs <- employees_turning_over * (
      input$literature_cost + 
      input$orientation_hours * input$hr_specialist_wage +
      input$training_hours * input$weighted_avg_pay * 0.5 +
      input$training_hours * input$weighted_avg_pay * 0.5
    )
    
    # Performance difference
    performance_difference <- employees_turning_over * input$performance_difference
    
    total_cost <- total_separation_costs + replacement_costs + training_costs + performance_difference
    cost_per_employee <- total_cost / employees_turning_over
    
    list(
      total_cost = total_cost,
      cost_per_employee = cost_per_employee,
      turnover_rate = input$turnover_rate,
      total_separation_costs = total_separation_costs,
      total_replacement_costs = replacement_costs,
      total_training_costs = training_costs,
      performance_difference = performance_difference,
      employees_turning_over = employees_turning_over
    )
  }, error = function(e) {
    cat("ERROR in turnover calculation:", e$message, "\n")
    return(NULL)
  })
  
  if (!is.null(turnover_result)) {
    cat("✓ Turnover Cost: $", format(round(turnover_result$total_cost), big.mark = ","), "\n")
    cat("✓ Cost per Employee: $", format(round(turnover_result$cost_per_employee, 2), big.mark = ","), "\n")
    cat("✓ Turnover Rate: ", turnover_result$turnover_rate, "%\n")
    cat("✓ Employees Turning Over: ", round(turnover_result$employees_turning_over), "\n")
    
    # Validate calculations
    if (turnover_result$total_cost > 0) cat("✓ Total cost is positive\n")
    if (turnover_result$cost_per_employee > 0) cat("✓ Cost per employee is positive\n")
    if (turnover_result$employees_turning_over > 0) cat("✓ Employees turning over is positive\n")
    
    # Check for functional turnover
    if (turnover_result$performance_difference < 0) {
      cat("✓ Functional turnover detected (negative performance difference)\n")
    }
  }
  
  # Test absenteeism costs
  cat("\n--- Absenteeism Cost Test ---\n")
  absenteeism_result <- tryCatch({
    input <- scenario$absenteeism
    
    # Calculate components
    total_scheduled_hours <- input$total_employees * input$hours_per_week * input$weeks_per_year
    absenteeism_rate <- (input$absenteeism_hours_lost / total_scheduled_hours) * 100
    
    avg_annual_salary <- input$weighted_avg_hourly_wage * 1960  # 40 hours * 49 weeks
    benefits_per_year <- avg_annual_salary * input$benefits_percentage
    benefits_per_hour <- benefits_per_year / (input$hours_per_week * input$weeks_per_year)
    total_compensation_per_hour <- input$weighted_avg_hourly_wage + benefits_per_hour
    
    total_compensation_lost <- input$absenteeism_hours_lost * total_compensation_per_hour
    
    supervisor_hours_lost <- (input$supervisor_hours_per_week / 5) * input$num_supervisors * input$working_days_per_year
    supervisor_total_compensation <- input$supervisor_hourly_wage * (1 + input$benefits_percentage)
    total_supervisor_salary_lost <- supervisor_hours_lost * supervisor_total_compensation
    
    substitute_employee_costs <- input$absenteeism_hours_lost * input$substitute_hourly_wage
    
    productivity_loss <- input$absenteeism_hours_lost * total_compensation_per_hour * input$productivity_loss_percentage
    
    total_cost <- total_compensation_lost + total_supervisor_salary_lost + substitute_employee_costs + productivity_loss
    cost_per_employee <- total_cost / input$total_employees
    
    list(
      total_cost = total_cost,
      cost_per_employee = cost_per_employee,
      absenteeism_rate = absenteeism_rate,
      total_compensation_lost = total_compensation_lost,
      total_supervisor_salary_lost = total_supervisor_salary_lost,
      substitute_employee_costs = substitute_employee_costs,
      productivity_loss = productivity_loss
    )
  }, error = function(e) {
    cat("ERROR in absenteeism calculation:", e$message, "\n")
    return(NULL)
  })
  
  if (!is.null(absenteeism_result)) {
    cat("✓ Total Absenteeism Cost: $", format(round(absenteeism_result$total_cost), big.mark = ","), "\n")
    cat("✓ Cost per Employee: $", format(round(absenteeism_result$cost_per_employee, 2), big.mark = ","), "\n")
    cat("✓ Absenteeism Rate: ", round(absenteeism_result$absenteeism_rate, 2), "%\n")
    
    # Validate calculations
    if (absenteeism_result$total_cost > 0) cat("✓ Total cost is positive\n")
    if (absenteeism_result$cost_per_employee > 0) cat("✓ Cost per employee is positive\n")
    if (absenteeism_result$absenteeism_rate > 0 && absenteeism_result$absenteeism_rate < 100) cat("✓ Absenteeism rate is reasonable\n")
  }
  
  # Test HC ROI
  cat("\n--- Human Capital ROI Test ---\n")
  hcroi_result <- tryCatch({
    input <- scenario$hcroi
    
    # Calculate HC ROI
    total_ftes <- input$total_employees + input$contingent_ftes
    hccf <- input$payroll_benefits + input$contingent_costs + input$absence_costs + input$turnover_costs
    hcrf <- input$total_revenue
    hcva <- hcrf - hccf
    hcroi <- (hcva / hccf) * 100
    hcroi_dollar_per_employee <- hcva / total_ftes
    
    list(
      hcrf = hcrf,
      hccf = hccf,
      hcva = hcva,
      hcroi = hcroi,
      hcroi_dollar_per_employee = hcroi_dollar_per_employee,
      total_ftes = total_ftes
    )
  }, error = function(e) {
    cat("ERROR in HC ROI calculation:", e$message, "\n")
    return(NULL)
  })
  
  if (!is.null(hcroi_result)) {
    cat("✓ Human Capital Revenue Factor: $", format(round(hcroi_result$hcrf), big.mark = ","), "\n")
    cat("✓ Human Capital Cost Factor: $", format(round(hcroi_result$hccf), big.mark = ","), "\n")
    cat("✓ Human Capital Value Added: $", format(round(hcroi_result$hcva), big.mark = ","), "\n")
    cat("✓ Human Capital ROI: ", round(hcroi_result$hcroi, 2), "%\n")
    cat("✓ HC ROI per Employee: $", format(round(hcroi_result$hcroi_dollar_per_employee), big.mark = ","), "\n")
    cat("✓ Total FTEs: ", hcroi_result$total_ftes, "\n")
    
    # Validate calculations
    if (hcroi_result$hcrf > 0) cat("✓ Revenue factor is positive\n")
    if (hcroi_result$hccf > 0) cat("✓ Cost factor is positive\n")
    if (hcroi_result$total_ftes > 0) cat("✓ Total FTEs is positive\n")
    
    # Check ROI logic
    if (hcroi_result$hcrf > hcroi_result$hccf) {
      cat("✓ Revenue exceeds costs (positive ROI expected)\n")
    } else {
      cat("⚠ Revenue less than costs (negative ROI expected)\n")
    }
  }
  
  # Return results for summary
  list(
    scenario_name = scenario$name,
    turnover = turnover_result,
    absenteeism = absenteeism_result,
    hcroi = hcroi_result
  )
}

# Function to run all tests and generate summary
run_all_tests <- function() {
  cat("Human Capital Robustness Test Suite\n")
  cat("Testing turnover costs, absenteeism costs, and HC ROI calculations\n")
  cat("=", 80, "\n")
  
  results <- list()
  
  for (scenario_name in names(test_scenarios)) {
    scenario <- test_scenarios[[scenario_name]]
    results[[scenario_name]] <- run_test_scenario(scenario)
  }
  
  # Generate summary report
  cat("\n" , "=", 80, "\n")
  cat("SUMMARY REPORT\n")
  cat("=", 80, "\n")
  
  summary_data <- data.frame(
    Scenario = character(),
    Turnover_Cost = numeric(),
    Turnover_Rate = numeric(),
    Absenteeism_Cost = numeric(),
    Absenteeism_Rate = numeric(),
    HC_ROI = numeric(),
    HC_ROI_per_Employee = numeric(),
    Status = character(),
    stringsAsFactors = FALSE
  )
  
  for (scenario_name in names(results)) {
    result <- results[[scenario_name]]
    
    if (!is.null(result$turnover) && !is.null(result$absenteeism) && !is.null(result$hcroi)) {
      status <- "PASS"
      
      # Check for potential issues
      if (result$turnover$total_cost <= 0) status <- "FAIL - Invalid turnover cost"
      if (result$absenteeism$total_cost <= 0) status <- "FAIL - Invalid absenteeism cost"
      if (is.na(result$hcroi$hcroi) || is.infinite(result$hcroi$hcroi)) status <- "FAIL - Invalid ROI"
      
      summary_data <- rbind(summary_data, data.frame(
        Scenario = result$scenario_name,
        Turnover_Cost = round(result$turnover$total_cost),
        Turnover_Rate = result$turnover$turnover_rate,
        Absenteeism_Cost = round(result$absenteeism$total_cost),
        Absenteeism_Rate = round(result$absenteeism$absenteeism_rate, 2),
        HC_ROI = round(result$hcroi$hcroi, 2),
        HC_ROI_per_Employee = round(result$hcroi$hcroi_dollar_per_employee),
        Status = status,
        stringsAsFactors = FALSE
      ))
    } else {
      summary_data <- rbind(summary_data, data.frame(
        Scenario = result$scenario_name,
        Turnover_Cost = NA,
        Turnover_Rate = NA,
        Absenteeism_Cost = NA,
        Absenteeism_Rate = NA,
        HC_ROI = NA,
        HC_ROI_per_Employee = NA,
        Status = "FAIL - Calculation error",
        stringsAsFactors = FALSE
      ))
    }
  }
  
  # Print summary table
  print(summary_data)
  
  # Print key insights
  cat("\nKEY INSIGHTS:\n")
  cat("-", nrow(summary_data), "scenarios tested\n")
  cat("-", sum(summary_data$Status == "PASS"), "scenarios passed\n")
  cat("-", sum(summary_data$Status != "PASS"), "scenarios failed\n")
  
  if (any(summary_data$Status != "PASS")) {
    cat("\nFAILED SCENARIOS:\n")
    failed <- summary_data[summary_data$Status != "PASS", ]
    print(failed[, c("Scenario", "Status")])
  }
  
  # Check for edge cases
  cat("\nEDGE CASE ANALYSIS:\n")
  if (any(summary_data$Turnover_Rate > 25, na.rm = TRUE)) {
    cat("- High turnover scenarios detected (>25%)\n")
  }
  if (any(summary_data$Absenteeism_Rate > 10, na.rm = TRUE)) {
    cat("- High absenteeism scenarios detected (>10%)\n")
  }
  if (any(summary_data$HC_ROI < 0, na.rm = TRUE)) {
    cat("- Negative ROI scenarios detected\n")
  }
  if (any(summary_data$HC_ROI > 100, na.rm = TRUE)) {
    cat("- Very high ROI scenarios detected (>100%)\n")
  }
  
  return(summary_data)
}

# Run the tests
test_results <- run_all_tests()

# Save results to file
write.csv(test_results, "human_capital_robustness_test_results.csv", row.names = FALSE)
cat("\nResults saved to: human_capital_robustness_test_results.csv\n") 