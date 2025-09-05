# Integration Functions for HRIS Simulator and HC ROI Calculations
# This file provides functions to automatically update cost estimates when new data is generated

# Function to calculate costs from HRIS simulator data
calculate_costs_from_simulator_data <- function(employee_data, turnover_data, company_performance = "Average") {
  
  # Extract key parameters from simulator data
  total_employees <- nrow(employee_data)
  active_employees <- sum(employee_data$status == "Active")
  turnover_count <- nrow(turnover_data)
  turnover_rate <- (turnover_count / total_employees) * 100
  
  # Calculate average salary and benefits
  avg_salary <- mean(employee_data$salary, na.rm = TRUE)
  avg_hourly_wage <- avg_salary / (40 * 52) # Assuming 40 hours per week, 52 weeks per year
  
  # Calculate absenteeism metrics
  total_absenteeism_days <- sum(employee_data$absenteeism_days, na.rm = TRUE)
  absenteeism_hours_lost <- total_absenteeism_days * 8 # Assuming 8 hours per day
  absenteeism_rate <- (total_absenteeism_days / (active_employees * 250)) * 100 # Assuming 250 working days per year
  
  # Estimate benefits percentage based on company performance
  benefits_percentage <- switch(company_performance,
    "Excellent" = 0.40,
    "Good" = 0.35,
    "Average" = 0.30,
    "Poor" = 0.25,
    "Critical" = 0.20,
    0.30
  )
  
  # Calculate supervisor metrics
  num_supervisors <- max(1, round(active_employees / 15)) # Assume 1 supervisor per 15 employees
  supervisor_hourly_wage <- avg_hourly_wage * 1.5 # Assume supervisors earn 50% more
  
  # Estimate other costs based on company performance and size
  hr_specialist_wage <- avg_hourly_wage * 1.3
  weighted_avg_pay <- avg_hourly_wage * (1 + benefits_percentage)
  
  # Calculate substitute costs and productivity loss
  substitute_employee_costs <- absenteeism_hours_lost * avg_hourly_wage * 0.8 # 80% of regular wage
  productivity_loss <- absenteeism_hours_lost * avg_hourly_wage * 0.15 # 15% productivity loss
  
  # Estimate turnover costs based on performance
  performance_multiplier <- switch(company_performance,
    "Excellent" = 0.8, # Lower costs for excellent performance
    "Good" = 0.9,
    "Average" = 1.0,
    "Poor" = 1.2, # Higher costs for poor performance
    "Critical" = 1.5,
    1.0
  )
  
  # Calculate estimated turnover costs
  base_turnover_cost_per_employee <- avg_salary * 0.5 # Assume 50% of salary as base turnover cost
  total_turnover_costs <- turnover_count * base_turnover_cost_per_employee * performance_multiplier
  
  # Calculate HC ROI parameters
  total_revenue <- avg_salary * active_employees * 3 # Assume 3x salary as revenue per employee
  total_expenses <- total_revenue * 0.8 # Assume 80% of revenue as expenses
  payroll_benefits <- avg_salary * active_employees * (1 + benefits_percentage)
  contingent_costs <- payroll_benefits * 0.15 # Assume 15% of payroll as contingent costs
  absence_costs <- substitute_employee_costs + productivity_loss
  
  # Return calculated parameters
  list(
    # Turnover parameters
    turnover_total_employees = total_employees,
    turnover_rate = turnover_rate,
    hr_specialist_wage = hr_specialist_wage,
    weighted_avg_pay = weighted_avg_pay,
    separation_pay_weeks = 1,
    unemployment_tax_rate = 5.4,
    base_unemployment_rate = 5.0,
    avg_weeks_before_turnover = 18,
    job_availability_fees = 350,
    job_availability_hours = 3,
    pre_employment_admin_hours = 5,
    candidates_per_position = 3,
    test_materials_cost = 12,
    test_scoring_cost = 12,
    drug_test_cost = 45,
    dept_rep_rate = 42,
    meetings_per_hire = 0.333,
    travel_per_candidate = 95,
    moving_per_hire = 3000,
    post_employment_hours = 2,
    medical_examiner_rate = 55,
    medical_supplies_cost = 135,
    literature_cost = 20,
    orientation_hours = 16,
    trainee_rate = 25.42,
    training_hours = 40,
    instructor_rate = 48,
    training_sessions = 10,
    training_attribution = 0.5,
    experienced_employee_rate = 35,
    productivity_reduction = 0.5,
    trainees_per_supervisor = 2,
    performance_difference = total_turnover_costs * 0.3, # Assume 30% of turnover costs as performance difference
    
    # Absenteeism parameters
    absenteeism_total_employees = active_employees,
    absenteeism_hours_lost = absenteeism_hours_lost,
    weighted_avg_hourly_wage = weighted_avg_pay,
    benefits_percentage = benefits_percentage,
    supervisor_hourly_wage = supervisor_hourly_wage,
    supervisor_hours_per_week = 3.4,
    num_supervisors = num_supervisors,
    substitute_employee_costs = substitute_employee_costs,
    productivity_loss = productivity_loss,
    hours_per_week = 40,
    weeks_per_year = 49,
    working_days_per_year = 245,
    
    # HC ROI parameters
    total_revenue = total_revenue,
    total_expenses = total_expenses,
    payroll_benefits = payroll_benefits,
    contingent_costs = contingent_costs,
    total_employees = active_employees,
    contingent_ftes = round(active_employees * 0.2), # Assume 20% contingent workers
    absence_costs = absence_costs,
    turnover_costs = total_turnover_costs,
    
    # Summary statistics
    summary = list(
      total_employees = total_employees,
      active_employees = active_employees,
      turnover_count = turnover_count,
      turnover_rate = turnover_rate,
      avg_salary = avg_salary,
      absenteeism_days = total_absenteeism_days,
      absenteeism_rate = absenteeism_rate,
      company_performance = company_performance
    )
  )
}

# Function to update HC ROI module inputs from simulator data
update_hcroi_from_simulator <- function(session, simulator_data, company_performance = "Average") {
  
  # Extract employee and turnover data
  employee_data <- simulator_data$employee_data
  turnover_data <- simulator_data$turnover_data
  
  # Calculate costs
  cost_params <- calculate_costs_from_simulator_data(employee_data, turnover_data, company_performance)
  
  # Update turnover inputs
  updateNumericInput(session, "turnover_total_employees", value = cost_params$turnover_total_employees)
  updateNumericInput(session, "turnover_rate", value = cost_params$turnover_rate)
  updateNumericInput(session, "hr_specialist_wage", value = cost_params$hr_specialist_wage)
  updateNumericInput(session, "weighted_avg_pay", value = cost_params$weighted_avg_pay)
  updateNumericInput(session, "separation_pay_weeks", value = cost_params$separation_pay_weeks)
  updateNumericInput(session, "unemployment_tax_rate", value = cost_params$unemployment_tax_rate)
  updateNumericInput(session, "base_unemployment_rate", value = cost_params$base_unemployment_rate)
  updateNumericInput(session, "avg_weeks_before_turnover", value = cost_params$avg_weeks_before_turnover)
  updateNumericInput(session, "job_availability_fees", value = cost_params$job_availability_fees)
  updateNumericInput(session, "job_availability_hours", value = cost_params$job_availability_hours)
  updateNumericInput(session, "pre_employment_admin_hours", value = cost_params$pre_employment_admin_hours)
  updateNumericInput(session, "candidates_per_position", value = cost_params$candidates_per_position)
  updateNumericInput(session, "test_materials_cost", value = cost_params$test_materials_cost)
  updateNumericInput(session, "test_scoring_cost", value = cost_params$test_scoring_cost)
  updateNumericInput(session, "drug_test_cost", value = cost_params$drug_test_cost)
  updateNumericInput(session, "dept_rep_rate", value = cost_params$dept_rep_rate)
  updateNumericInput(session, "meetings_per_hire", value = cost_params$meetings_per_hire)
  updateNumericInput(session, "travel_per_candidate", value = cost_params$travel_per_candidate)
  updateNumericInput(session, "moving_per_hire", value = cost_params$moving_per_hire)
  updateNumericInput(session, "post_employment_hours", value = cost_params$post_employment_hours)
  updateNumericInput(session, "medical_examiner_rate", value = cost_params$medical_examiner_rate)
  updateNumericInput(session, "medical_supplies_cost", value = cost_params$medical_supplies_cost)
  updateNumericInput(session, "literature_cost", value = cost_params$literature_cost)
  updateNumericInput(session, "orientation_hours", value = cost_params$orientation_hours)
  updateNumericInput(session, "trainee_rate", value = cost_params$trainee_rate)
  updateNumericInput(session, "training_hours", value = cost_params$training_hours)
  updateNumericInput(session, "instructor_rate", value = cost_params$instructor_rate)
  updateNumericInput(session, "training_sessions", value = cost_params$training_sessions)
  updateNumericInput(session, "training_attribution", value = cost_params$training_attribution)
  updateNumericInput(session, "experienced_employee_rate", value = cost_params$experienced_employee_rate)
  updateNumericInput(session, "productivity_reduction", value = cost_params$productivity_reduction)
  updateNumericInput(session, "trainees_per_supervisor", value = cost_params$trainees_per_supervisor)
  updateNumericInput(session, "performance_difference", value = cost_params$performance_difference)
  
  # Update absenteeism inputs
  updateNumericInput(session, "absenteeism_total_employees", value = cost_params$absenteeism_total_employees)
  updateNumericInput(session, "absenteeism_hours_lost", value = cost_params$absenteeism_hours_lost)
  updateNumericInput(session, "weighted_avg_hourly_wage", value = cost_params$weighted_avg_hourly_wage)
  updateNumericInput(session, "benefits_percentage", value = cost_params$benefits_percentage)
  updateNumericInput(session, "supervisor_hourly_wage", value = cost_params$supervisor_hourly_wage)
  updateNumericInput(session, "supervisor_hours_per_week", value = cost_params$supervisor_hours_per_week)
  updateNumericInput(session, "num_supervisors", value = cost_params$num_supervisors)
  updateNumericInput(session, "substitute_employee_costs", value = cost_params$substitute_employee_costs)
  updateNumericInput(session, "productivity_loss", value = cost_params$productivity_loss)
  updateNumericInput(session, "hours_per_week", value = cost_params$hours_per_week)
  updateNumericInput(session, "weeks_per_year", value = cost_params$weeks_per_year)
  updateNumericInput(session, "working_days_per_year", value = cost_params$working_days_per_year)
  
  # Update HC ROI inputs
  updateNumericInput(session, "total_revenue", value = cost_params$total_revenue)
  updateNumericInput(session, "total_expenses", value = cost_params$total_expenses)
  updateNumericInput(session, "payroll_benefits", value = cost_params$payroll_benefits)
  updateNumericInput(session, "contingent_costs", value = cost_params$contingent_costs)
  updateNumericInput(session, "total_employees", value = cost_params$total_employees)
  updateNumericInput(session, "contingent_ftes", value = cost_params$contingent_ftes)
  updateNumericInput(session, "absence_costs", value = cost_params$absence_costs)
  updateNumericInput(session, "turnover_costs", value = cost_params$turnover_costs)
  
  # Return summary for notification
  cost_params$summary
}

# Function to generate part-time worker data
generate_part_time_workers <- function(total_employees, part_time_percentage = 0.3) {
  
  part_time_count <- round(total_employees * part_time_percentage)
  full_time_count <- total_employees - part_time_count
  
  # Generate part-time worker data
  part_time_data <- data.frame(
    employee_id = paste0("PT", str_pad(1:part_time_count, 3, pad = "0")),
    first_name = sample(c("Alex", "Jordan", "Casey", "Taylor", "Morgan", "Riley", "Quinn", "Avery", "Parker", "Drew"), part_time_count, replace = TRUE),
    last_name = sample(c("Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"), part_time_count, replace = TRUE),
    department = sample(c("Customer Service", "Sales", "Operations", "Administration"), part_time_count, replace = TRUE),
    level = "Entry",
    hire_date = sample(seq(as.Date("2023-01-01"), as.Date("2024-12-31"), by = "day"), part_time_count),
    salary = rnorm(part_time_count, 25000, 5000), # Lower salary for part-time
    performance_rating = rnorm(part_time_count, 3.2, 0.6),
    absenteeism_days = rpois(part_time_count, 5), # Lower absenteeism for part-time
    status = "Active",
    employment_type = "Part-Time",
    hours_per_week = sample(c(20, 25, 30), part_time_count, replace = TRUE)
  )
  
  # Generate full-time worker data
  full_time_data <- data.frame(
    employee_id = paste0("FT", str_pad(1:full_time_count, 3, pad = "0")),
    first_name = sample(c("James", "Mary", "John", "Patricia", "Robert", "Jennifer", "Michael", "Linda"), full_time_count, replace = TRUE),
    last_name = sample(c("Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis"), full_time_count, replace = TRUE),
    department = sample(c("Production", "Sales", "Marketing", "HR", "Finance", "IT", "Operations", "Customer Service"), full_time_count, replace = TRUE),
    level = sample(c("Entry", "Intermediate", "Senior", "Manager", "Director"), full_time_count, replace = TRUE, prob = c(0.4, 0.3, 0.2, 0.08, 0.02)),
    hire_date = sample(seq(as.Date("2018-01-01"), as.Date("2024-12-31"), by = "day"), full_time_count),
    salary = rnorm(full_time_count, 50000, 15000),
    performance_rating = rnorm(full_time_count, 3.5, 0.8),
    absenteeism_days = rpois(full_time_count, 8),
    status = "Active",
    employment_type = "Full-Time",
    hours_per_week = rep(40, full_time_count)
  )
  
  # Combine data
  combined_data <- rbind(part_time_data, full_time_data)
  
  # Adjust salaries based on level and employment type
  level_multipliers <- c(Entry = 0.7, Intermediate = 1.0, Senior = 1.3, Manager = 1.6, Director = 2.0)
  combined_data$salary <- combined_data$salary * level_multipliers[combined_data$level]
  
  # Adjust for part-time workers
  combined_data$salary[combined_data$employment_type == "Part-Time"] <- 
    combined_data$salary[combined_data$employment_type == "Part-Time"] * 0.6
  
  return(combined_data)
}

# Function to calculate overtime costs
calculate_overtime_costs <- function(employee_data, overtime_threshold = 40) {
  
  # Calculate overtime hours for each employee
  employee_data$overtime_hours <- pmax(0, employee_data$hours_per_week - overtime_threshold)
  employee_data$overtime_rate <- employee_data$salary / (employee_data$hours_per_week * 52) * 1.5 # 1.5x regular rate
  
  # Calculate overtime costs
  employee_data$overtime_cost <- employee_data$overtime_hours * employee_data$overtime_rate * 52 # Annual cost
  
  # Summary statistics
  total_overtime_hours <- sum(employee_data$overtime_hours, na.rm = TRUE)
  total_overtime_cost <- sum(employee_data$overtime_cost, na.rm = TRUE)
  employees_with_overtime <- sum(employee_data$overtime_hours > 0, na.rm = TRUE)
  
  list(
    total_overtime_hours = total_overtime_hours,
    total_overtime_cost = total_overtime_cost,
    employees_with_overtime = employees_with_overtime,
    avg_overtime_hours = total_overtime_hours / max(1, employees_with_overtime),
    avg_overtime_cost = total_overtime_cost / max(1, employees_with_overtime),
    employee_data = employee_data
  )
}

# Function to create workforce planning summary
create_workforce_planning_summary <- function(employee_data, overtime_data) {
  
  # Employment type breakdown
  employment_breakdown <- employee_data %>%
    group_by(employment_type) %>%
    summarise(
      count = n(),
      avg_salary = mean(salary, na.rm = TRUE),
      avg_hours = mean(hours_per_week, na.rm = TRUE),
      total_cost = sum(salary, na.rm = TRUE)
    )
  
  # Department breakdown with overtime
  dept_breakdown <- employee_data %>%
    left_join(overtime_data$employee_data %>% select(employee_id, overtime_hours, overtime_cost), by = "employee_id") %>%
    group_by(department) %>%
    summarise(
      total_employees = n(),
      full_time = sum(employment_type == "Full-Time"),
      part_time = sum(employment_type == "Part-Time"),
      total_salary = sum(salary, na.rm = TRUE),
      total_overtime_hours = sum(overtime_hours, na.rm = TRUE),
      total_overtime_cost = sum(overtime_cost, na.rm = TRUE),
      avg_overtime_hours = mean(overtime_hours, na.rm = TRUE)
    )
  
  # Cost efficiency analysis
  cost_efficiency <- employee_data %>%
    left_join(overtime_data$employee_data %>% select(employee_id, overtime_hours, overtime_cost), by = "employee_id") %>%
    mutate(
      total_cost = salary + coalesce(overtime_cost, 0),
      cost_per_hour = total_cost / (hours_per_week * 52),
      efficiency_ratio = salary / total_cost
    ) %>%
    group_by(employment_type) %>%
    summarise(
      avg_cost_per_hour = mean(cost_per_hour, na.rm = TRUE),
      avg_efficiency = mean(efficiency_ratio, na.rm = TRUE),
      total_cost = sum(total_cost, na.rm = TRUE)
    )
  
  list(
    employment_breakdown = employment_breakdown,
    dept_breakdown = dept_breakdown,
    cost_efficiency = cost_efficiency,
    overtime_summary = list(
      total_overtime_hours = overtime_data$total_overtime_hours,
      total_overtime_cost = overtime_data$total_overtime_cost,
      employees_with_overtime = overtime_data$employees_with_overtime
    )
  )
}

# Export functions
list(
  calculate_costs_from_simulator_data = calculate_costs_from_simulator_data,
  update_hcroi_from_simulator = update_hcroi_from_simulator,
  generate_part_time_workers = generate_part_time_workers,
  calculate_overtime_costs = calculate_overtime_costs,
  create_workforce_planning_summary = create_workforce_planning_summary
) 