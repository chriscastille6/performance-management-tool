# Narrative Examples for Human Capital ROI Analysis
# This file provides realistic scenarios to help students understand cost measurement and ROI

# Load simulation-based example
source("simulation_based_example.R")

# Example 1: Tech Startup - High Growth, High Turnover
tech_startup_example <- list(
  name = "TechStart Inc. - High Growth Startup",
  description = "A rapidly growing software company experiencing high turnover due to competitive market and rapid scaling",
  
  # Company Background
  background = "TechStart Inc. is a 3-year-old software company that has grown from 50 to 300 employees in the past 18 months. The company is experiencing 35% annual turnover due to competitive hiring in the tech industry and rapid organizational changes.",
  
  # Turnover Parameters
  turnover = list(
    total_employees = 300,
    turnover_rate = 35,
    hr_specialist_wage = 45,
    weighted_avg_pay = 38,
    separation_pay_weeks = 2,
    job_availability_fees = 800,
    job_availability_hours = 6,
    pre_employment_admin_hours = 3,
    candidates_per_position = 5,
    test_materials_cost = 75,
    test_scoring_cost = 35,
    drug_test_cost = 100,
    travel_per_candidate = 400,
    moving_per_hire = 5000,
    post_employment_hours = 2,
    medical_examiner_rate = 60,
    medical_supplies_cost = 35,
    literature_cost = 35,
    orientation_hours = 12,
    training_hours = 60,
    performance_difference = 15000
  ),
  
  # Absenteeism Parameters
  absenteeism = list(
    total_employees = 300,
    hours_per_week = 40,
    weeks_per_year = 52,
    absenteeism_hours_lost = 25000,
    weighted_avg_hourly_wage = 38,
    benefits_percentage = 0.35,
    supervisor_hours_per_week = 4,
    num_supervisors = 30,
    working_days_per_year = 260,
    supervisor_hourly_wage = 45,
    substitute_hourly_wage = 30,
    productivity_loss_percentage = 0.20
  ),
  
  # HC ROI Parameters
  hcroi = list(
    total_revenue = 75000000,
    total_expenses = 60000000,
    payroll_benefits = 18000000,
    contingent_costs = 4500000,
    total_employees = 300,
    contingent_ftes = 75,
    absence_costs = 250000,
    turnover_costs = 5250000
  ),
  
  # Learning Objectives
  learning_objectives = c(
    "Understand how rapid growth impacts turnover costs",
    "Analyze the relationship between competitive markets and turnover",
    "Calculate the true cost of high turnover in a growth environment",
    "Evaluate the impact of turnover on organizational performance"
  ),
  
  # Key Insights
  key_insights = c(
    "High turnover in tech startups can cost millions annually",
    "Competitive hiring markets significantly increase replacement costs",
    "Rapid scaling creates additional training and onboarding expenses",
    "Performance differences between departing and new employees are substantial"
  )
)

# Example 2: Healthcare Organization - High Absenteeism
healthcare_example <- list(
  name = "We Care Hospital - Healthcare Organization",
  description = "A large hospital system experiencing high absenteeism due to healthcare worker burnout and staffing challenges",
  
  # Company Background
  background = "We Care Hospital is a 500-bed hospital with 3,000 employees across various departments. The organization is experiencing 4.2% absenteeism due to healthcare worker burnout, COVID-19 impacts, and staffing shortages in the healthcare industry.",
  
  # Turnover Parameters
  turnover = list(
    total_employees = 3000,
    turnover_rate = 18,
    hr_specialist_wage = 35,
    weighted_avg_pay = 28,
    separation_pay_weeks = 1.5,
    job_availability_fees = 500,
    job_availability_hours = 4,
    pre_employment_admin_hours = 2,
    candidates_per_position = 3,
    test_materials_cost = 50,
    test_scoring_cost = 25,
    drug_test_cost = 75,
    travel_per_candidate = 150,
    moving_per_hire = 2000,
    post_employment_hours = 1,
    medical_examiner_rate = 50,
    medical_supplies_cost = 25,
    literature_cost = 25,
    orientation_hours = 8,
    training_hours = 40,
    performance_difference = 8000
  ),
  
  # Absenteeism Parameters (from teaching materials)
  absenteeism = list(
    total_employees = 3000,
    hours_per_week = 40,
    weeks_per_year = 49,
    absenteeism_hours_lost = 88200,
    weighted_avg_hourly_wage = 25.63,
    benefits_percentage = 0.39,
    supervisor_hours_per_week = 3.4,
    num_supervisors = 100,
    working_days_per_year = 245,
    supervisor_hourly_wage = 31.79,
    substitute_hourly_wage = 20,
    productivity_loss_percentage = 0.15
  ),
  
  # HC ROI Parameters
  hcroi = list(
    total_revenue = 450000000,
    total_expenses = 360000000,
    payroll_benefits = 108000000,
    contingent_costs = 18000000,
    total_employees = 3000,
    contingent_ftes = 600,
    absence_costs = 466400,
    turnover_costs = 4320000
  ),
  
  # Learning Objectives
  learning_objectives = c(
    "Understand the 12-step absenteeism costing process",
    "Analyze healthcare-specific absenteeism challenges",
    "Calculate the impact of high absenteeism on organizational costs",
    "Evaluate the relationship between absenteeism and patient care quality"
  ),
  
  # Key Insights
  key_insights = c(
    "Healthcare absenteeism costs can exceed $450,000 annually",
    "Supervisor time managing absences is a significant hidden cost",
    "Substitute worker costs and productivity losses are substantial",
    "High absenteeism impacts patient care quality and safety"
  )
)

# Example 3: Manufacturing Company - Balanced Operations
manufacturing_example <- list(
  name = "Precision Manufacturing Co. - Stable Operations",
  description = "A well-established manufacturing company with moderate turnover and absenteeism, focusing on operational efficiency",
  
  # Company Background
  background = "Precision Manufacturing Co. is a 50-year-old company with 800 employees producing automotive parts. The company has stable operations with moderate turnover (12%) and absenteeism (2.8%) due to strong retention programs and good working conditions.",
  
  # Turnover Parameters
  turnover = list(
    total_employees = 800,
    turnover_rate = 12,
    hr_specialist_wage = 28,
    weighted_avg_pay = 22,
    separation_pay_weeks = 1,
    job_availability_fees = 400,
    job_availability_hours = 3,
    pre_employment_admin_hours = 2,
    candidates_per_position = 3,
    test_materials_cost = 40,
    test_scoring_cost = 20,
    drug_test_cost = 60,
    travel_per_candidate = 120,
    moving_per_hire = 1500,
    post_employment_hours = 1,
    medical_examiner_rate = 45,
    medical_supplies_cost = 20,
    literature_cost = 20,
    orientation_hours = 6,
    training_hours = 30,
    performance_difference = 5000
  ),
  
  # Absenteeism Parameters
  absenteeism = list(
    total_employees = 800,
    hours_per_week = 40,
    weeks_per_year = 52,
    absenteeism_hours_lost = 15000,
    weighted_avg_hourly_wage = 22,
    benefits_percentage = 0.30,
    supervisor_hours_per_week = 3,
    num_supervisors = 40,
    working_days_per_year = 260,
    supervisor_hourly_wage = 30,
    substitute_hourly_wage = 18,
    productivity_loss_percentage = 0.12
  ),
  
  # HC ROI Parameters
  hcroi = list(
    total_revenue = 120000000,
    total_expenses = 96000000,
    payroll_benefits = 28800000,
    contingent_costs = 3600000,
    total_employees = 800,
    contingent_ftes = 120,
    absence_costs = 120000,
    turnover_costs = 1152000
  ),
  
  # Learning Objectives
  learning_objectives = c(
    "Analyze the benefits of stable operations on human capital costs",
    "Understand how retention programs impact turnover costs",
    "Calculate ROI in a mature, efficient organization",
    "Evaluate the relationship between operational stability and HC ROI"
  ),
  
  # Key Insights
  key_insights = c(
    "Stable operations result in lower human capital costs",
    "Retention programs can significantly reduce turnover expenses",
    "Moderate absenteeism is manageable with proper planning",
    "Mature organizations often have better HC ROI due to efficiency"
  )
)

# Example 4: Retail Chain - High Turnover, Low Absenteeism
retail_example <- list(
  name = "QuickMart Retail - High Turnover Retail",
  description = "A national retail chain experiencing high turnover but low absenteeism due to part-time workforce and flexible scheduling",
  
  # Company Background
  background = "QuickMart Retail operates 200 stores nationwide with 2,500 employees, primarily part-time workers. The company experiences 45% annual turnover due to seasonal work, low wages, and high competition, but only 1.5% absenteeism due to flexible scheduling and part-time workforce.",
  
  # Turnover Parameters
  turnover = list(
    total_employees = 2500,
    turnover_rate = 45,
    hr_specialist_wage = 25,
    weighted_avg_pay = 15,
    separation_pay_weeks = 0.5,
    job_availability_fees = 200,
    job_availability_hours = 2,
    pre_employment_admin_hours = 1,
    candidates_per_position = 2,
    test_materials_cost = 20,
    test_scoring_cost = 10,
    drug_test_cost = 40,
    travel_per_candidate = 50,
    moving_per_hire = 500,
    post_employment_hours = 0.5,
    medical_examiner_rate = 40,
    medical_supplies_cost = 15,
    literature_cost = 10,
    orientation_hours = 4,
    training_hours = 16,
    performance_difference = 2000
  ),
  
  # Absenteeism Parameters
  absenteeism = list(
    total_employees = 2500,
    hours_per_week = 30,
    weeks_per_year = 52,
    absenteeism_hours_lost = 8000,
    weighted_avg_hourly_wage = 15,
    benefits_percentage = 0.20,
    supervisor_hours_per_week = 2,
    num_supervisors = 125,
    working_days_per_year = 260,
    supervisor_hourly_wage = 22,
    substitute_hourly_wage = 12,
    productivity_loss_percentage = 0.10
  ),
  
  # HC ROI Parameters
  hcroi = list(
    total_revenue = 180000000,
    total_expenses = 144000000,
    payroll_benefits = 43200000,
    contingent_costs = 7200000,
    total_employees = 2500,
    contingent_ftes = 500,
    absence_costs = 80000,
    turnover_costs = 6750000
  ),
  
  # Learning Objectives
  learning_objectives = c(
    "Analyze the impact of high turnover in retail environments",
    "Understand how part-time workforces affect absenteeism",
    "Calculate costs in low-wage, high-turnover industries",
    "Evaluate the relationship between workforce flexibility and costs"
  ),
  
  # Key Insights
  key_insights = c(
    "High turnover in retail can cost millions despite low wages",
    "Part-time workforces may have lower absenteeism rates",
    "Low-wage industries still face significant turnover costs",
    "Flexible scheduling can reduce absenteeism but not turnover"
  )
)

# Example 5: Consulting Firm - Low Turnover, High Performance
consulting_example <- list(
  name = "Strategic Consulting Group - High Performance",
  description = "A boutique consulting firm with low turnover and high performance, focusing on knowledge workers and specialized expertise",
  
  # Company Background
  background = "Strategic Consulting Group is a boutique consulting firm with 150 highly skilled consultants. The company experiences only 8% annual turnover due to excellent compensation, strong culture, and career development opportunities. However, when turnover occurs, the performance difference is significant due to specialized knowledge.",
  
  # Turnover Parameters
  turnover = list(
    total_employees = 150,
    turnover_rate = 8,
    hr_specialist_wage = 55,
    weighted_avg_pay = 45,
    separation_pay_weeks = 3,
    job_availability_fees = 1200,
    job_availability_hours = 8,
    pre_employment_admin_hours = 4,
    candidates_per_position = 8,
    test_materials_cost = 100,
    test_scoring_cost = 50,
    drug_test_cost = 120,
    travel_per_candidate = 600,
    moving_per_hire = 8000,
    post_employment_hours = 3,
    medical_examiner_rate = 70,
    medical_supplies_cost = 50,
    literature_cost = 50,
    orientation_hours = 20,
    training_hours = 80,
    performance_difference = 25000
  ),
  
  # Absenteeism Parameters
  absenteeism = list(
    total_employees = 150,
    hours_per_week = 45,
    weeks_per_year = 52,
    absenteeism_hours_lost = 3000,
    weighted_avg_hourly_wage = 45,
    benefits_percentage = 0.40,
    supervisor_hours_per_week = 2,
    num_supervisors = 15,
    working_days_per_year = 260,
    supervisor_hourly_wage = 55,
    substitute_hourly_wage = 35,
    productivity_loss_percentage = 0.25
  ),
  
  # HC ROI Parameters
  hcroi = list(
    total_revenue = 45000000,
    total_expenses = 31500000,
    payroll_benefits = 13500000,
    contingent_costs = 900000,
    total_employees = 150,
    contingent_ftes = 30,
    absence_costs = 30000,
    turnover_costs = 360000
  ),
  
  # Learning Objectives
  learning_objectives = c(
    "Analyze the impact of knowledge worker turnover",
    "Understand how specialized expertise affects replacement costs",
    "Calculate ROI in high-performance organizations",
    "Evaluate the relationship between compensation and retention"
  ),
  
  # Key Insights
  key_insights = c(
    "Knowledge worker turnover has extremely high replacement costs",
    "Specialized expertise creates significant performance differences",
    "High compensation can be justified by low turnover costs",
    "Consulting firms prioritize retention due to knowledge loss"
  )
)

# Example 6: Simulation-Based Example - TechFlow Solutions
simulation_example <- function() {
  # Generate simulation-based example
  sim_data <- generate_simulation_based_example()
  
  # Convert simulation data to narrative example format
  list(
    name = paste0(sim_data$company_name, " - Simulation-Based Analysis"),
    description = "A realistic example generated from HRIS simulation data, demonstrating how actual employee data can be used for HCROI calculations",
    
    # Company Background
    background = sim_data$background,
    
    # Turnover Parameters (converted from simulation data)
    turnover = list(
      total_employees = sim_data$total_employees,
      turnover_rate = sim_data$turnover_rate,
      hr_specialist_wage = 45,
      weighted_avg_pay = sim_data$avg_salary / 2080, # Convert annual to hourly
      separation_pay_weeks = 2,
      job_availability_fees = 800,
      job_availability_hours = 6,
      pre_employment_admin_hours = 3,
      candidates_per_position = 5,
      test_materials_cost = 75,
      test_scoring_cost = 35,
      drug_test_cost = 100,
      travel_per_candidate = 400,
      moving_per_hire = 5000,
      post_employment_hours = 2,
      medical_examiner_rate = 60,
      medical_supplies_cost = 35,
      literature_cost = 35,
      orientation_hours = 12,
      training_hours = 60,
      performance_difference = sim_data$avg_salary * 0.3
    ),
    
    # Absenteeism Parameters (converted from simulation data)
    absenteeism = list(
      total_employees = sim_data$total_employees,
      hours_per_week = 40,
      weeks_per_year = 52,
      absenteeism_hours_lost = sim_data$avg_absenteeism_days * sim_data$total_employees * 8, # Convert days to hours
      weighted_avg_hourly_wage = sim_data$avg_salary / 2080,
      benefits_percentage = 0.35,
      supervisor_hours_per_week = 4,
      num_supervisors = ceiling(sim_data$total_employees / 15), # 1 supervisor per 15 employees
      working_days_per_year = 260,
      supervisor_hourly_wage = 45,
      substitute_hourly_wage = sim_data$avg_salary / 2080 * 0.8, # 80% of average salary
      productivity_loss_percentage = 60
    ),
    
    # HC ROI Parameters (from simulation calculations)
    hcroi = list(
      total_revenue = sim_data$total_hc_return * 5, # Estimate revenue as 5x HC return
      total_expenses = sim_data$total_hc_investment * 0.8, # Estimate expenses as 80% of HC investment
      payroll_benefits = sim_data$total_payroll,
      contingent_costs = sim_data$total_payroll * 0.1, # 10% of payroll for contingent workers
      total_employees = sim_data$total_employees,
      contingent_ftes = ceiling(sim_data$total_employees * 0.1), # 10% contingent workers
      absence_costs = sim_data$absenteeism_cost,
      turnover_costs = sim_data$total_turnover_cost
    ),
    
    # Learning Objectives
    learning_objectives = sim_data$learning_objectives,
    
    # Key Insights
    key_insights = sim_data$key_insights,
    
    # Additional simulation data
    simulation_data = sim_data
  )
}

# Function to get all examples
get_narrative_examples <- function() {
  list(
    tech_startup = tech_startup_example,
    healthcare = healthcare_example,
    manufacturing = manufacturing_example,
    retail = retail_example,
    consulting = consulting_example,
    simulation = simulation_example()
  )
}

# Function to get example by name
get_example_by_name <- function(example_name) {
  examples <- get_narrative_examples()
  if (example_name %in% names(examples)) {
    return(examples[[example_name]])
  } else {
    stop("Example not found. Available examples: ", paste(names(examples), collapse = ", "))
  }
}

# Function to apply example parameters to app inputs
apply_example_to_app <- function(example_name, session) {
  example <- get_example_by_name(example_name)
  
  # Apply turnover parameters
  if (!is.null(example$turnover)) {
    for (param in names(example$turnover)) {
      updateNumericInput(session, paste0("turnover_", param), value = example$turnover[[param]])
    }
  }
  
  # Apply absenteeism parameters
  if (!is.null(example$absenteeism)) {
    for (param in names(example$absenteeism)) {
      updateNumericInput(session, paste0("absenteeism_", param), value = example$absenteeism[[param]])
    }
  }
  
  # Apply HC ROI parameters
  if (!is.null(example$hcroi)) {
    for (param in names(example$hcroi)) {
      updateNumericInput(session, paste0("hcroi_", param), value = example$hcroi[[param]])
    }
  }
}

# Function to generate example summary
generate_example_summary <- function(example_name) {
  example <- get_example_by_name(example_name)
  
  summary <- paste0(
    "<h3>", example$name, "</h3>",
    "<p><strong>Description:</strong> ", example$description, "</p>",
    "<p><strong>Background:</strong> ", example$background, "</p>",
    "<h4>Key Parameters:</h4>",
    "<ul>",
    "<li><strong>Total Employees:</strong> ", example$turnover$total_employees, "</li>",
    "<li><strong>Turnover Rate:</strong> ", example$turnover$turnover_rate, "%</li>",
    "<li><strong>Absenteeism Hours Lost:</strong> ", format(example$absenteeism$absenteeism_hours_lost, big.mark = ","), "</li>",
    "<li><strong>Total Revenue:</strong> $", format(example$hcroi$total_revenue, big.mark = ","), "</li>",
    "</ul>",
    "<h4>Learning Objectives:</h4>",
    "<ul>",
    paste0("<li>", example$learning_objectives, "</li>", collapse = ""),
    "</ul>",
    "<h4>Key Insights:</h4>",
    "<ul>",
    paste0("<li>", example$key_insights, "</li>", collapse = ""),
    "</ul>"
  )
  
  return(summary)
}

# Function to create example comparison table
create_example_comparison <- function() {
  examples <- get_narrative_examples()
  
  comparison_data <- data.frame(
    Industry = sapply(examples, function(x) x$name),
    Employees = sapply(examples, function(x) x$turnover$total_employees),
    Turnover_Rate = sapply(examples, function(x) x$turnover$turnover_rate),
    Absenteeism_Hours = sapply(examples, function(x) x$absenteeism$absenteeism_hours_lost),
    Revenue = sapply(examples, function(x) x$hcroi$total_revenue),
    Payroll_Benefits = sapply(examples, function(x) x$hcroi$payroll_benefits),
    stringsAsFactors = FALSE
  )
  
  # Format numbers
  comparison_data$Revenue_Formatted <- paste0("$", format(comparison_data$Revenue, big.mark = ","))
  comparison_data$Payroll_Formatted <- paste0("$", format(comparison_data$Payroll_Benefits, big.mark = ","))
  
  return(comparison_data)
}

# Export functions for use in the app
list(
  get_narrative_examples = get_narrative_examples,
  get_example_by_name = get_example_by_name,
  apply_example_to_app = apply_example_to_app,
  generate_example_summary = generate_example_summary,
  create_example_comparison = create_example_comparison
) 