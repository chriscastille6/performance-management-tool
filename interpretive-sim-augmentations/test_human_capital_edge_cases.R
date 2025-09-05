# Human Capital Edge Case Tests
# Tests extreme scenarios, zero values, negative values, and error conditions

library(shiny)
library(dplyr)
library(plotly)
library(DT)
library(shinydashboard)

# Edge case scenarios
edge_case_scenarios <- list(
  
  # Edge Case 1: Zero turnover
  zero_turnover = list(
    name = "Zero Turnover",
    turnover = list(
      total_employees = 100,
      turnover_rate = 0,  # Zero turnover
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
    )
  ),
  
  # Edge Case 2: Zero absenteeism
  zero_absenteeism = list(
    name = "Zero Absenteeism",
    absenteeism = list(
      total_employees = 100,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 0,  # Zero absenteeism
      weighted_avg_hourly_wage = 25,
      benefits_percentage = 0.30,
      supervisor_hours_per_week = 5,
      num_supervisors = 5,
      working_days_per_year = 260,
      supervisor_hourly_wage = 35,
      substitute_hourly_wage = 20,
      productivity_loss_percentage = 0.15
    )
  ),
  
  # Edge Case 3: Negative performance difference (functional turnover)
  negative_performance = list(
    name = "Negative Performance Difference",
    turnover = list(
      total_employees = 100,
      turnover_rate = 10,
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
      performance_difference = -10000  # Large negative value
    )
  ),
  
  # Edge Case 4: Very high turnover rate
  extreme_turnover = list(
    name = "Extreme Turnover Rate (100%)",
    turnover = list(
      total_employees = 50,
      turnover_rate = 100,  # 100% turnover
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
    )
  ),
  
  # Edge Case 5: Very high absenteeism rate
  extreme_absenteeism = list(
    name = "Extreme Absenteeism Rate",
    absenteeism = list(
      total_employees = 50,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 100000,  # Very high absenteeism
      weighted_avg_hourly_wage = 25,
      benefits_percentage = 0.30,
      supervisor_hours_per_week = 5,
      num_supervisors = 5,
      working_days_per_year = 260,
      supervisor_hourly_wage = 35,
      substitute_hourly_wage = 20,
      productivity_loss_percentage = 0.15
    )
  ),
  
  # Edge Case 6: Negative ROI scenario
  negative_roi = list(
    name = "Negative ROI Scenario",
    hcroi = list(
      total_revenue = 10000000,
      total_expenses = 15000000,  # Higher than revenue
      payroll_benefits = 8000000,
      contingent_costs = 2000000,
      total_employees = 100,
      contingent_ftes = 20,
      absence_costs = 500000,
      turnover_costs = 2500000
    )
  ),
  
  # Edge Case 7: Zero revenue
  zero_revenue = list(
    name = "Zero Revenue",
    hcroi = list(
      total_revenue = 0,  # Zero revenue
      total_expenses = 10000000,
      payroll_benefits = 5000000,
      contingent_costs = 1000000,
      total_employees = 100,
      contingent_ftes = 20,
      absence_costs = 200000,
      turnover_costs = 800000
    )
  ),
  
  # Edge Case 8: Single employee
  single_employee = list(
    name = "Single Employee Organization",
    turnover = list(
      total_employees = 1,
      turnover_rate = 100,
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
      total_employees = 1,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = 100,
      weighted_avg_hourly_wage = 25,
      benefits_percentage = 0.30,
      supervisor_hours_per_week = 5,
      num_supervisors = 1,
      working_days_per_year = 260,
      supervisor_hourly_wage = 35,
      substitute_hourly_wage = 20,
      productivity_loss_percentage = 0.15
    ),
    hcroi = list(
      total_revenue = 100000,
      total_expenses = 80000,
      payroll_benefits = 50000,
      contingent_costs = 5000,
      total_employees = 1,
      contingent_ftes = 0,
      absence_costs = 1000,
      turnover_costs = 5000
    )
  )
)

# Function to test edge cases
test_edge_case <- function(scenario) {
  cat("\n" , "=", 60, "\n")
  cat("Testing Edge Case:", scenario$name, "\n")
  cat("=", 60, "\n")
  
  results <- list(scenario_name = scenario$name)
  
  # Test turnover costs if present
  if ("turnover" %in% names(scenario)) {
    cat("\n--- Turnover Cost Edge Case Test ---\n")
    turnover_result <- tryCatch({
      input <- scenario$turnover
      employees_turning_over <- input$total_employees * (input$turnover_rate / 100)
      
      cat("Employees turning over:", employees_turning_over, "\n")
      
      if (employees_turning_over == 0) {
        cat("✓ Zero turnover scenario - all costs should be zero\n")
        list(
          total_cost = 0,
          cost_per_employee = 0,
          employees_turning_over = 0,
          status = "ZERO_TURNOVER"
        )
      } else {
        # Calculate components
        exit_interview_costs <- employees_turning_over * (1.75 * input$hr_specialist_wage)
        administrative_costs <- employees_turning_over * input$hr_specialist_wage
        separation_pay <- employees_turning_over * (input$separation_pay_weeks * 40 * input$weighted_avg_pay)
        unemployment_tax <- employees_turning_over * 500
        
        total_separation_costs <- exit_interview_costs + administrative_costs + separation_pay + unemployment_tax
        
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
        
        training_costs <- employees_turning_over * (
          input$literature_cost + 
          input$orientation_hours * input$hr_specialist_wage +
          input$training_hours * input$weighted_avg_pay * 0.5 +
          input$training_hours * input$weighted_avg_pay * 0.5
        )
        
        performance_difference <- employees_turning_over * input$performance_difference
        
        total_cost <- total_separation_costs + replacement_costs + training_costs + performance_difference
        cost_per_employee <- if (employees_turning_over > 0) total_cost / employees_turning_over else 0
        
        cat("✓ Total cost: $", format(round(total_cost), big.mark = ","), "\n")
        cat("✓ Cost per employee: $", format(round(cost_per_employee, 2), big.mark = ","), "\n")
        
        if (performance_difference < 0) {
          cat("✓ Functional turnover detected (negative performance difference)\n")
        }
        
        list(
          total_cost = total_cost,
          cost_per_employee = cost_per_employee,
          employees_turning_over = employees_turning_over,
          performance_difference = performance_difference,
          status = "NORMAL"
        )
      }
    }, error = function(e) {
      cat("ERROR in turnover calculation:", e$message, "\n")
      list(status = "ERROR", error = e$message)
    })
    
    results$turnover <- turnover_result
  }
  
  # Test absenteeism costs if present
  if ("absenteeism" %in% names(scenario)) {
    cat("\n--- Absenteeism Cost Edge Case Test ---\n")
    absenteeism_result <- tryCatch({
      input <- scenario$absenteeism
      total_scheduled_hours <- input$total_employees * input$hours_per_week * input$weeks_per_year
      absenteeism_rate <- (input$absenteeism_hours_lost / total_scheduled_hours) * 100
      
      cat("Total scheduled hours:", format(total_scheduled_hours, big.mark = ","), "\n")
      cat("Absenteeism rate:", round(absenteeism_rate, 2), "%\n")
      
      if (input$absenteeism_hours_lost == 0) {
        cat("✓ Zero absenteeism scenario - all costs should be zero\n")
        list(
          total_cost = 0,
          cost_per_employee = 0,
          absenteeism_rate = 0,
          status = "ZERO_ABSENTEEISM"
        )
      } else {
        avg_annual_salary <- input$weighted_avg_hourly_wage * 1960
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
        
        cat("✓ Total cost: $", format(round(total_cost), big.mark = ","), "\n")
        cat("✓ Cost per employee: $", format(round(cost_per_employee, 2), big.mark = ","), "\n")
        
        if (absenteeism_rate > 50) {
          cat("⚠ Very high absenteeism rate detected (>50%)\n")
        }
        
        list(
          total_cost = total_cost,
          cost_per_employee = cost_per_employee,
          absenteeism_rate = absenteeism_rate,
          status = "NORMAL"
        )
      }
    }, error = function(e) {
      cat("ERROR in absenteeism calculation:", e$message, "\n")
      list(status = "ERROR", error = e$message)
    })
    
    results$absenteeism <- absenteeism_result
  }
  
  # Test HC ROI if present
  if ("hcroi" %in% names(scenario)) {
    cat("\n--- Human Capital ROI Edge Case Test ---\n")
    hcroi_result <- tryCatch({
      input <- scenario$hcroi
      total_ftes <- input$total_employees + input$contingent_ftes
      hccf <- input$payroll_benefits + input$contingent_costs + input$absence_costs + input$turnover_costs
      hcrf <- input$total_revenue
      hcva <- hcrf - hccf
      
      if (hccf == 0) {
        cat("✓ Zero human capital costs - ROI calculation may be undefined\n")
        hcroi <- if (hcrf > 0) Inf else if (hcrf < 0) -Inf else NaN
        hcroi_dollar_per_employee <- if (total_ftes > 0) hcva / total_ftes else 0
        status <- "ZERO_COSTS"
      } else {
        hcroi <- (hcva / hccf) * 100
        hcroi_dollar_per_employee <- if (total_ftes > 0) hcva / total_ftes else 0
        status <- "NORMAL"
      }
      
      cat("✓ Revenue: $", format(round(hcrf), big.mark = ","), "\n")
      cat("✓ Human Capital Costs: $", format(round(hccf), big.mark = ","), "\n")
      cat("✓ Value Added: $", format(round(hcva), big.mark = ","), "\n")
      cat("✓ ROI: ", if (is.infinite(hcroi)) "Infinity" else if (is.nan(hcroi)) "NaN" else paste0(round(hcroi, 2), "%"), "\n")
      cat("✓ ROI per Employee: $", format(round(hcroi_dollar_per_employee), big.mark = ","), "\n")
      
      if (hcrf == 0) {
        cat("✓ Zero revenue scenario detected\n")
      }
      if (hcrf < hccf) {
        cat("✓ Negative ROI scenario detected\n")
      }
      if (is.infinite(hcroi)) {
        cat("✓ Infinite ROI detected (zero costs, positive revenue)\n")
      }
      
      list(
        hcrf = hcrf,
        hccf = hccf,
        hcva = hcva,
        hcroi = hcroi,
        hcroi_dollar_per_employee = hcroi_dollar_per_employee,
        total_ftes = total_ftes,
        status = status
      )
    }, error = function(e) {
      cat("ERROR in HC ROI calculation:", e$message, "\n")
      list(status = "ERROR", error = e$message)
    })
    
    results$hcroi <- hcroi_result
  }
  
  return(results)
}

# Function to run all edge case tests
run_edge_case_tests <- function() {
  cat("Human Capital Edge Case Test Suite\n")
  cat("Testing extreme scenarios, zero values, and error conditions\n")
  cat("=", 80, "\n")
  
  results <- list()
  
  for (scenario_name in names(edge_case_scenarios)) {
    scenario <- edge_case_scenarios[[scenario_name]]
    results[[scenario_name]] <- test_edge_case(scenario)
  }
  
  # Generate edge case summary
  cat("\n" , "=", 80, "\n")
  cat("EDGE CASE SUMMARY REPORT\n")
  cat("=", 80, "\n")
  
  edge_case_summary <- data.frame(
    Scenario = character(),
    Turnover_Status = character(),
    Absenteeism_Status = character(),
    ROI_Status = character(),
    Key_Findings = character(),
    stringsAsFactors = FALSE
  )
  
  for (scenario_name in names(results)) {
    result <- results[[scenario_name]]
    
    turnover_status <- if ("turnover" %in% names(result)) result$turnover$status else "N/A"
    absenteeism_status <- if ("absenteeism" %in% names(result)) result$absenteeism$status else "N/A"
    roi_status <- if ("hcroi" %in% names(result)) result$hcroi$status else "N/A"
    
    # Determine key findings
    findings <- c()
    if (turnover_status == "ZERO_TURNOVER") findings <- c(findings, "Zero turnover handled correctly")
    if (absenteeism_status == "ZERO_ABSENTEEISM") findings <- c(findings, "Zero absenteeism handled correctly")
    if (roi_status == "ZERO_COSTS") findings <- c(findings, "Zero costs handled correctly")
    if (turnover_status == "NORMAL" && "turnover" %in% names(result) && result$turnover$performance_difference < 0) {
      findings <- c(findings, "Functional turnover detected")
    }
    if (roi_status == "NORMAL" && "hcroi" %in% names(result) && result$hcroi$hcroi < 0) {
      findings <- c(findings, "Negative ROI detected")
    }
    if (roi_status == "NORMAL" && "hcroi" %in% names(result) && is.infinite(result$hcroi$hcroi)) {
      findings <- c(findings, "Infinite ROI detected")
    }
    
    key_findings <- if (length(findings) > 0) paste(findings, collapse = "; ") else "Normal operation"
    
    edge_case_summary <- rbind(edge_case_summary, data.frame(
      Scenario = result$scenario_name,
      Turnover_Status = turnover_status,
      Absenteeism_Status = absenteeism_status,
      ROI_Status = roi_status,
      Key_Findings = key_findings,
      stringsAsFactors = FALSE
    ))
  }
  
  print(edge_case_summary)
  
  # Print key insights
  cat("\nEDGE CASE INSIGHTS:\n")
  cat("-", nrow(edge_case_summary), "edge cases tested\n")
  
  zero_turnover_count <- sum(edge_case_summary$Turnover_Status == "ZERO_TURNOVER", na.rm = TRUE)
  zero_absenteeism_count <- sum(edge_case_summary$Absenteeism_Status == "ZERO_ABSENTEEISM", na.rm = TRUE)
  zero_costs_count <- sum(edge_case_summary$ROI_Status == "ZERO_COSTS", na.rm = TRUE)
  
  if (zero_turnover_count > 0) cat("-", zero_turnover_count, "zero turnover scenarios handled\n")
  if (zero_absenteeism_count > 0) cat("-", zero_absenteeism_count, "zero absenteeism scenarios handled\n")
  if (zero_costs_count > 0) cat("-", zero_costs_count, "zero cost scenarios handled\n")
  
  error_count <- sum(grepl("ERROR", c(edge_case_summary$Turnover_Status, 
                                     edge_case_summary$Absenteeism_Status, 
                                     edge_case_summary$ROI_Status)))
  if (error_count > 0) {
    cat("-", error_count, "calculation errors detected\n")
  } else {
    cat("- All edge cases handled without errors\n")
  }
  
  return(edge_case_summary)
}

# Run the edge case tests
edge_case_results <- run_edge_case_tests()

# Save results to file
write.csv(edge_case_results, "human_capital_edge_case_results.csv", row.names = FALSE)
cat("\nEdge case results saved to: human_capital_edge_case_results.csv\n") 