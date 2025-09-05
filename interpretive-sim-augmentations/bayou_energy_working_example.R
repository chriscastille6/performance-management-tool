# Bayou Energy Services - Comprehensive Working Example
# Oil & Gas firm in South Louisiana with integrated absenteeism, turnover, and HCROI analysis

library(dplyr)
library(stringr)

# Company Profile
bayou_energy_profile <- list(
  company_name = "Bayou Energy Services",
  industry = "Oil & Gas Services",
  location = "South Louisiana",
  total_employees = 1000,
  description = "Bayou Energy Services is a mid-sized oil and gas services company operating in South Louisiana. The company provides drilling, well maintenance, and pipeline services to major energy producers in the Gulf Coast region.",
  
  # Employee Distribution by Level
  employee_distribution = data.frame(
    level = c("Level 1", "Level 2", "Level 3", "Level 4", "Level 5"),
    employees = c(400, 300, 200, 80, 20),
    avg_salary = c(55000, 75000, 97500, 125000, 160000),
    hourly_rate = c(26.44, 36.06, 46.88, 60.10, 76.92)
  ),
  
  # Industry-specific parameters
  turnover_rate = 18.0,  # 18% annual turnover
  absenteeism_rate = 3.5,  # 3.5% absenteeism rate
  benefits_percentage = 0.38,  # 38% benefits
  hours_per_week = 40,
  weeks_per_year = 52,
  working_days_per_year = 260
)

# Calculate weighted average hourly wage
bayou_energy_profile$weighted_avg_hourly_wage <- sum(
  bayou_energy_profile$employee_distribution$employees * 
  bayou_energy_profile$employee_distribution$hourly_rate
) / bayou_energy_profile$total_employees

# PART A: ABSENTEEISM COST CALCULATION
calculate_bayou_absenteeism_costs <- function() {
  
  # Step 1: Calculate total hours lost due to absenteeism
  total_hours_lost <- bayou_energy_profile$total_employees * 
                     bayou_energy_profile$absenteeism_rate / 100 * 
                     bayou_energy_profile$hours_per_week * 
                     bayou_energy_profile$weeks_per_year
  
  # Step 2: Calculate weighted average hourly wage with benefits
  weighted_avg_hourly_wage_with_benefits <- bayou_energy_profile$weighted_avg_hourly_wage * 
                                           (1 + bayou_energy_profile$benefits_percentage)
  
  # Step 3: Calculate direct wage costs
  direct_wage_costs <- total_hours_lost * weighted_avg_hourly_wage_with_benefits
  
  # Step 4: Calculate supervisor costs (4 hours per week per supervisor)
  num_supervisors <- ceiling(bayou_energy_profile$total_employees / 15)  # 1 supervisor per 15 employees
  supervisor_hourly_wage <- bayou_energy_profile$weighted_avg_hourly_wage * 1.3  # 30% premium
  supervisor_hours_per_week <- 4
  supervisor_costs <- num_supervisors * supervisor_hours_per_week * 
                     bayou_energy_profile$weeks_per_year * supervisor_hourly_wage
  
  # Step 5: Calculate substitute employee costs
  substitute_hourly_wage <- bayou_energy_profile$weighted_avg_hourly_wage * 0.8  # 80% of regular wage
  substitute_costs <- total_hours_lost * substitute_hourly_wage
  
  # Step 6: Calculate productivity loss (60% of direct wage costs)
  productivity_loss <- direct_wage_costs * 0.6
  
  # Total absenteeism costs
  total_absenteeism_costs <- direct_wage_costs + supervisor_costs + substitute_costs + productivity_loss
  
  return(list(
    total_hours_lost = total_hours_lost,
    weighted_avg_hourly_wage = bayou_energy_profile$weighted_avg_hourly_wage,
    weighted_avg_hourly_wage_with_benefits = weighted_avg_hourly_wage_with_benefits,
    direct_wage_costs = direct_wage_costs,
    supervisor_costs = supervisor_costs,
    substitute_costs = substitute_costs,
    productivity_loss = productivity_loss,
    total_absenteeism_costs = total_absenteeism_costs,
    num_supervisors = num_supervisors,
    supervisor_hourly_wage = supervisor_hourly_wage
  ))
}

# PART B: TURNOVER COST CALCULATION
calculate_bayou_turnover_costs <- function() {
  
  # Calculate number of employees turning over
  employees_turning_over <- bayou_energy_profile$total_employees * 
                           bayou_energy_profile$turnover_rate / 100
  
  # HR specialist wage (industry average for Oil & Gas)
  hr_specialist_wage <- 35.00
  
  # SEPARATION COSTS
  # S1: Exit Interview (1 hour HR + 0.75 hour employee)
  exit_interview_hr_cost <- 1 * hr_specialist_wage * employees_turning_over
  exit_interview_employee_cost <- 0.75 * bayou_energy_profile$weighted_avg_hourly_wage * employees_turning_over
  s1_exit_interview <- exit_interview_hr_cost + exit_interview_employee_cost
  
  # S2: Administrative Functions (1 hour per employee)
  s2_admin_functions <- 1 * hr_specialist_wage * employees_turning_over
  
  # S3: Separation Pay (2 weeks)
  separation_pay_weeks <- 2
  s3_separation_pay <- bayou_energy_profile$weighted_avg_hourly_wage * 40 * separation_pay_weeks * employees_turning_over
  
  # S4: Unemployment Tax
  unemployment_tax_rate <- 5.4
  base_unemployment_rate <- 5.0
  penalty_rate <- (unemployment_tax_rate - base_unemployment_rate) / 100
  penalty_cost <- penalty_rate * 10000 * (bayou_energy_profile$total_employees + employees_turning_over)
  additional_tax <- (unemployment_tax_rate / 100) * 10000 * employees_turning_over
  s4_unemployment_tax <- penalty_cost + additional_tax
  
  total_separation_costs <- s1_exit_interview + s2_admin_functions + s3_separation_pay + s4_unemployment_tax
  
  # REPLACEMENT COSTS
  # R1: Job Availability
  job_availability_fees <- 500
  job_availability_hours <- 4
  r1_job_availability <- (job_availability_fees + (job_availability_hours * hr_specialist_wage)) * employees_turning_over
  
  # R2: Pre-Employment Admin
  pre_employment_admin_hours <- 3
  r2_pre_employment_admin <- pre_employment_admin_hours * hr_specialist_wage * employees_turning_over
  
  # R3: Entrance Interviews
  candidates_per_position <- 4
  total_interviews <- employees_turning_over * candidates_per_position
  r3_entrance_interview <- 1 * hr_specialist_wage * total_interviews
  
  # R4: Testing
  test_materials_cost <- 75
  test_scoring_cost <- 35
  drug_test_cost <- 120
  r4_testing <- (test_materials_cost + test_scoring_cost + drug_test_cost) * total_interviews
  
  # R5: Staff Meeting
  dept_rep_rate <- 45
  meetings_per_hire <- 0.333
  r5_staff_meeting <- (hr_specialist_wage + dept_rep_rate) * (employees_turning_over * meetings_per_hire)
  
  # R6: Travel/Moving
  travel_per_candidate <- 300
  moving_per_hire <- 4000
  r6_travel_moving <- (travel_per_candidate * total_interviews) + (moving_per_hire * employees_turning_over)
  
  # R7: Post-Employment Info
  post_employment_hours <- 2
  r7_post_employment <- post_employment_hours * hr_specialist_wage * employees_turning_over
  
  # R8: Medical Exams
  medical_examiner_rate <- 65
  medical_supplies_cost <- 40
  r8_medical_exams <- ((medical_examiner_rate * 1) + medical_supplies_cost) * employees_turning_over
  
  total_replacement_costs <- r1_job_availability + r2_pre_employment_admin + r3_entrance_interview + 
                            r4_testing + r5_staff_meeting + r6_travel_moving + r7_post_employment + r8_medical_exams
  
  # TRAINING COSTS
  # T1: Orientation
  literature_cost <- 25
  orientation_hours <- 16
  trainee_rate <- bayou_energy_profile$weighted_avg_hourly_wage
  orientation_cost <- orientation_hours * trainee_rate * employees_turning_over
  hr_orientation_cost <- 10 * 16 * hr_specialist_wage
  t1_orientation <- (literature_cost * employees_turning_over) + orientation_cost + hr_orientation_cost
  
  # T2: Formal Training
  training_hours <- 50
  instructor_rate <- 55
  training_sessions <- 12
  training_attribution <- 0.5
  instructor_cost <- training_hours * instructor_rate * training_sessions * training_attribution
  trainee_training_cost <- trainee_rate * employees_turning_over * training_hours
  t2_formal_training <- instructor_cost + trainee_training_cost
  
  # T3: On-the-Job Training
  experienced_employee_rate <- 40
  productivity_reduction <- 0.5
  trainees_per_supervisor <- 2
  supervisors_needed <- employees_turning_over / trainees_per_supervisor
  supervisor_cost <- training_hours * (experienced_employee_rate * productivity_reduction * supervisors_needed)
  trainee_ojt_cost <- training_hours * (trainee_rate * employees_turning_over)
  t3_ojt <- supervisor_cost + trainee_ojt_cost
  
  total_training_costs <- t1_orientation + t2_formal_training + t3_ojt
  
  # PERFORMANCE DIFFERENCE
  performance_difference <- bayou_energy_profile$weighted_avg_hourly_wage * 40 * 52 * 0.3 * employees_turning_over
  
  # TOTAL TURNOVER COST
  total_turnover_cost <- total_separation_costs + total_replacement_costs + total_training_costs + performance_difference
  cost_per_employee <- total_turnover_cost / employees_turning_over
  
  return(list(
    employees_turning_over = employees_turning_over,
    total_separation_costs = total_separation_costs,
    total_replacement_costs = total_replacement_costs,
    total_training_costs = total_training_costs,
    performance_difference = performance_difference,
    total_turnover_cost = total_turnover_cost,
    cost_per_employee = cost_per_employee,
    # Detailed breakdowns
    s1_exit_interview = s1_exit_interview,
    s2_admin_functions = s2_admin_functions,
    s3_separation_pay = s3_separation_pay,
    s4_unemployment_tax = s4_unemployment_tax,
    r1_job_availability = r1_job_availability,
    r2_pre_employment_admin = r2_pre_employment_admin,
    r3_entrance_interview = r3_entrance_interview,
    r4_testing = r4_testing,
    r5_staff_meeting = r5_staff_meeting,
    r6_travel_moving = r6_travel_moving,
    r7_post_employment = r7_post_employment,
    r8_medical_exams = r8_medical_exams,
    t1_orientation = t1_orientation,
    t2_formal_training = t2_formal_training,
    t3_ojt = t3_ojt
  ))
}

# PART C: HUMAN CAPITAL ROI CALCULATION
calculate_bayou_hcroi <- function(absenteeism_costs, turnover_costs) {
  
  # Financial parameters for Oil & Gas services company
  total_revenue <- 150000000  # $150M annual revenue
  total_expenses <- 120000000  # $120M total expenses
  payroll_benefits <- 45000000  # $45M payroll and benefits
  contingent_costs <- 8000000   # $8M contingent worker costs
  contingent_ftes <- 150        # 150 contingent workers
  
  # Use calculated costs from previous steps
  absence_costs <- absenteeism_costs$total_absenteeism_costs
  turnover_costs_input <- turnover_costs$total_turnover_cost
  
  # Calculate Human Capital Metrics
  # 1. Human Capital Revenue Factor (HCRF)
  hcrf <- total_revenue / bayou_energy_profile$total_employees
  
  # 2. Human Capital Cost Factor (HCCF)
  hccf <- payroll_benefits + contingent_costs + absence_costs + turnover_costs_input
  
  # 3. Human Capital Value Add (HCVA)
  adjusted_expenses <- total_expenses - payroll_benefits - contingent_costs - absence_costs - turnover_costs_input
  adjusted_profit_for_roi <- total_revenue - adjusted_expenses
  hcva <- adjusted_profit_for_roi / bayou_energy_profile$total_employees
  
  # 4. Human Capital Return on Investment (HCROI)
  hcroi <- adjusted_profit_for_roi / hccf
  
  # 5. HCROI Dollar per Employee
  total_ftes <- bayou_energy_profile$total_employees + contingent_ftes
  hcroi_dollar_per_employee <- adjusted_profit_for_roi / total_ftes
  
  return(list(
    total_revenue = total_revenue,
    total_expenses = total_expenses,
    payroll_benefits = payroll_benefits,
    contingent_costs = contingent_costs,
    absence_costs = absence_costs,
    turnover_costs = turnover_costs_input,
    hcrf = hcrf,
    hccf = hccf,
    hcva = hcva,
    hcroi = hcroi,
    hcroi_dollar_per_employee = hcroi_dollar_per_employee,
    adjusted_profit_for_roi = adjusted_profit_for_roi,
    total_ftes = total_ftes
  ))
}

# Generate complete example results
generate_bayou_example_results <- function() {
  
  # Calculate all three components
  absenteeism_results <- calculate_bayou_absenteeism_costs()
  turnover_results <- calculate_bayou_turnover_costs()
  hcroi_results <- calculate_bayou_hcroi(absenteeism_results, turnover_results)
  
  # Combine all results
  complete_results <- list(
    company_profile = bayou_energy_profile,
    absenteeism = absenteeism_results,
    turnover = turnover_results,
    hcroi = hcroi_results
  )
  
  return(complete_results)
}

# Function to create verification values for PDF
create_verification_values <- function() {
  results <- generate_bayou_example_results()
  
  verification <- list(
    # Absenteeism verification values
    absenteeism = list(
      total_employees = results$company_profile$total_employees,
      absenteeism_rate = results$company_profile$absenteeism_rate,
      total_hours_lost = round(results$absenteeism$total_hours_lost, 0),
      weighted_avg_hourly_wage = round(results$absenteeism$weighted_avg_hourly_wage, 2),
      benefits_percentage = results$company_profile$benefits_percentage * 100,
      num_supervisors = results$absenteeism$num_supervisors,
      supervisor_hourly_wage = round(results$absenteeism$supervisor_hourly_wage, 2),
      direct_wage_costs = round(results$absenteeism$direct_wage_costs, 0),
      supervisor_costs = round(results$absenteeism$supervisor_costs, 0),
      substitute_costs = round(results$absenteeism$substitute_costs, 0),
      productivity_loss = round(results$absenteeism$productivity_loss, 0),
      total_absenteeism_costs = round(results$absenteeism$total_absenteeism_costs, 0)
    ),
    
    # Turnover verification values
    turnover = list(
      total_employees = results$company_profile$total_employees,
      turnover_rate = results$company_profile$turnover_rate,
      employees_turning_over = results$turnover$employees_turning_over,
      hr_specialist_wage = 35.00,
      weighted_avg_pay = round(results$company_profile$weighted_avg_hourly_wage, 2),
      separation_pay_weeks = 2,
      unemployment_tax_rate = 5.4,
      base_unemployment_rate = 5.0,
      job_availability_fees = 500,
      job_availability_hours = 4,
      pre_employment_admin_hours = 3,
      candidates_per_position = 4,
      test_materials_cost = 75,
      test_scoring_cost = 35,
      drug_test_cost = 120,
      dept_rep_rate = 45,
      meetings_per_hire = 0.333,
      travel_per_candidate = 300,
      moving_per_hire = 4000,
      post_employment_hours = 2,
      medical_examiner_rate = 65,
      medical_supplies_cost = 40,
      literature_cost = 25,
      orientation_hours = 16,
      trainee_rate = round(results$company_profile$weighted_avg_hourly_wage, 2),
      training_hours = 50,
      instructor_rate = 55,
      training_sessions = 12,
      training_attribution = 0.5,
      experienced_employee_rate = 40,
      productivity_reduction = 0.5,
      trainees_per_supervisor = 2,
      performance_difference = round(results$turnover$performance_difference, 0),
      total_separation_costs = round(results$turnover$total_separation_costs, 0),
      total_replacement_costs = round(results$turnover$total_replacement_costs, 0),
      total_training_costs = round(results$turnover$total_training_costs, 0),
      total_turnover_cost = round(results$turnover$total_turnover_cost, 0),
      cost_per_employee = round(results$turnover$cost_per_employee, 0)
    ),
    
    # HCROI verification values
    hcroi = list(
      total_revenue = results$hcroi$total_revenue,
      total_expenses = results$hcroi$total_expenses,
      payroll_benefits = results$hcroi$payroll_benefits,
      contingent_costs = results$hcroi$contingent_costs,
      total_employees = results$company_profile$total_employees,
      contingent_ftes = 150,
      absence_costs = round(results$hcroi$absence_costs, 0),
      turnover_costs = round(results$hcroi$turnover_costs, 0),
      hcrf = round(results$hcroi$hcrf, 0),
      hccf = round(results$hcroi$hccf, 0),
      hcva = round(results$hcroi$hcva, 0),
      hcroi = round(results$hcroi$hcroi, 3),
      hcroi_percentage = round(results$hcroi$hcroi * 100, 1),
      hcroi_dollar_per_employee = round(results$hcroi$hcroi_dollar_per_employee, 0),
      adjusted_profit_for_roi = round(results$hcroi$adjusted_profit_for_roi, 0),
      total_ftes = results$hcroi$total_ftes
    )
  )
  
  return(verification)
}

# Test the complete example
if (FALSE) { # Set to TRUE to test
  results <- generate_bayou_example_results()
  verification <- create_verification_values()
  
  cat("=== Bayou Energy Services - Complete Working Example ===\n\n")
  cat("Company:", results$company_profile$company_name, "\n")
  cat("Industry:", results$company_profile$industry, "\n")
  cat("Location:", results$company_profile$location, "\n")
  cat("Total Employees:", results$company_profile$total_employees, "\n\n")
  
  cat("=== ABSENTEEISM COSTS ===\n")
  cat("Total Hours Lost:", format(verification$absenteeism$total_hours_lost, big.mark = ","), "\n")
  cat("Total Absenteeism Costs: $", format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), "\n\n")
  
  cat("=== TURNOVER COSTS ===\n")
  cat("Employees Turning Over:", verification$turnover$employees_turning_over, "\n")
  cat("Total Turnover Costs: $", format(verification$turnover$total_turnover_cost, big.mark = ","), "\n")
  cat("Cost per Employee: $", format(verification$turnover$cost_per_employee, big.mark = ","), "\n\n")
  
  cat("=== HUMAN CAPITAL ROI ===\n")
  cat("HCRF: $", format(verification$hcroi$hcrf, big.mark = ","), "\n")
  cat("HCCF: $", format(verification$hcroi$hccf, big.mark = ","), "\n")
  cat("HCVA: $", format(verification$hcroi$hcva, big.mark = ","), "\n")
  cat("HCROI: $", verification$hcroi$hcroi, " per dollar invested\n")
  cat("HCROI Dollar per Employee: $", format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), "\n")
} 