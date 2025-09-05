# Enhanced Human Capital ROI Module
# This module incorporates detailed calculations from teaching materials

library(dplyr)
library(plotly)
library(DT)

# Enhanced UI Component for HC ROI Module
enhanced_hc_roi_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      tabBox(
        title = "Human Capital ROI Analysis",
        id = ns("hc_roi_tabs"),
        width = 12,
        tabPanel("Turnover Cost Calculator",
                 fluidRow(
                   box(
                     title = "Export Turnover Analysis Report",
                     downloadButton(ns("export_turnover_pdf"), "Export Turnover Report (PDF)", class = "btn-success"),
                     p("Generate a detailed PDF report of your turnover cost analysis with academic references"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Quick Start",
                     p("Click 'Clear All Values' to start with blank inputs for your own analysis."),
                     actionButton(ns("clear_defaults"), "Clear All Values", class = "btn-warning btn-sm"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Organization Parameters",
                     numericInput(ns("turnover_total_employees"), "Total Employees", value = 1200, min = 100, max = 10000),
                     numericInput(ns("turnover_rate"), "Annual Turnover Rate (%)", value = 24, min = 0, max = 100, step = 0.1),
                     numericInput(ns("hr_specialist_wage"), "HR Specialist Hourly Wage + Benefits", value = 30, min = 20, max = 100),
                     numericInput(ns("weighted_avg_pay"), "Weighted Average Pay + Benefits", value = 26.11, min = 10, max = 100),
                     width = 6
                   ),
                   box(
                     title = "Separation Cost Parameters",
                     numericInput(ns("separation_pay_weeks"), "Separation Pay (weeks)", value = 1, min = 0, max = 10, step = 0.5),
                     numericInput(ns("unemployment_tax_rate"), "Unemployment Tax Rate (%)", value = 5.4, min = 0, max = 10, step = 0.1),
                     numericInput(ns("base_unemployment_rate"), "Base Unemployment Rate (%)", value = 5.0, min = 0, max = 10, step = 0.1),
                     numericInput(ns("avg_weeks_before_turnover"), "Average Weeks Before Turnover", value = 18, min = 1, max = 52),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Replacement Cost Parameters",
                     numericInput(ns("job_availability_fees"), "Job Availability Fees per Turnover", value = 350, min = 100, max = 1000),
                     numericInput(ns("job_availability_hours"), "HR Hours for Job Availability", value = 3, min = 1, max = 10),
                     numericInput(ns("pre_employment_admin_hours"), "Pre-Employment Admin Hours", value = 5, min = 1, max = 20),
                     numericInput(ns("candidates_per_position"), "Candidates per Position", value = 3, min = 1, max = 10),
                     numericInput(ns("test_materials_cost"), "Test Materials Cost per Candidate", value = 12, min = 5, max = 50),
                     numericInput(ns("test_scoring_cost"), "Test Scoring Cost per Candidate", value = 12, min = 5, max = 50),
                     numericInput(ns("drug_test_cost"), "Drug Test Cost per Candidate", value = 45, min = 20, max = 100),
                     width = 6
                   ),
                   box(
                     title = "Additional Replacement Parameters",
                     numericInput(ns("dept_rep_rate"), "Department Representative Rate", value = 42, min = 20, max = 100),
                     numericInput(ns("meetings_per_hire"), "Staff Meetings per Hire (1/3 = 0.333)", value = 0.333, min = 0.1, max = 1, step = 0.1),
                     numericInput(ns("travel_per_candidate"), "Travel Cost per Candidate", value = 95, min = 0, max = 500),
                     numericInput(ns("moving_per_hire"), "Moving Cost per Hire", value = 3000, min = 0, max = 10000),
                     numericInput(ns("post_employment_hours"), "Post-Employment Info Hours", value = 2, min = 0.5, max = 10),
                     numericInput(ns("medical_examiner_rate"), "Medical Examiner Rate", value = 55, min = 30, max = 100),
                     numericInput(ns("medical_supplies_cost"), "Medical Supplies Cost", value = 135, min = 50, max = 300),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Training Cost Parameters",
                     numericInput(ns("literature_cost"), "Informational Literature Cost", value = 20, min = 5, max = 100),
                     numericInput(ns("orientation_hours"), "Orientation Hours", value = 16, min = 8, max = 40),
                     numericInput(ns("trainee_rate"), "Trainee Rate", value = 25.42, min = 15, max = 50),
                     numericInput(ns("training_hours"), "Formal Training Hours", value = 40, min = 20, max = 80),
                     numericInput(ns("instructor_rate"), "Instructor Rate", value = 48, min = 30, max = 100),
                     numericInput(ns("training_sessions"), "Training Sessions per Year", value = 10, min = 1, max = 20),
                     numericInput(ns("training_attribution"), "Training Attribution to Turnover", value = 0.5, min = 0.1, max = 1, step = 0.1),
                     width = 6
                   ),
                   box(
                     title = "On-the-Job Training Parameters",
                     numericInput(ns("experienced_employee_rate"), "Experienced Employee Rate", value = 35, min = 20, max = 80),
                     numericInput(ns("productivity_reduction"), "Productivity Reduction During Training", value = 0.5, min = 0.1, max = 1, step = 0.1),
                     numericInput(ns("trainees_per_supervisor"), "Trainees per Supervisor", value = 2, min = 1, max = 5),
                     numericInput(ns("performance_difference"), "Performance Difference Cost", value = 200000, min = 0, max = 1000000),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Calculate Turnover Costs",
                     actionButton(ns("calculate_turnover"), "Calculate Turnover Costs", class = "btn-primary btn-lg", style = "width: 100%;"),
                     width = 12
                   )
                 ),
                 conditionalPanel(
                   condition = sprintf("input['%s'] > 0", ns('calculate_turnover')),
                   fluidRow(
                     box(
                       title = "Turnover Cost Flow Analysis",
                       plotlyOutput(ns("turnover_sankey"), height = "auto"),
                       width = 12
                     )
                   ),
                   fluidRow(
                     box(
                       title = "Turnover Cost Calculation",
                       valueBoxOutput(ns("total_turnover_cost"), width = 12),
                       valueBoxOutput(ns("turnover_cost_per_employee"), width = 12),
                       valueBoxOutput(ns("turnover_rate_display"), width = 12),
                       width = 12
                     )
                   ),
                   fluidRow(
                     box(
                       title = "Detailed Cost Breakdown",
                       DTOutput(ns("turnover_steps_table")),
                       width = 12
                     )
                   )
                 )
        ),
        tabPanel("Absenteeism Cost Calculator",
                 fluidRow(
                   box(
                     title = "Export Absenteeism Analysis Report",
                     downloadButton(ns("export_absenteeism_pdf"), "Export Absenteeism Report (PDF)", class = "btn-success"),
                     p("Generate a detailed PDF report of your absenteeism cost analysis with academic references"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Quick Start",
                     p("Click 'Clear All Values' to start with blank inputs for your own analysis."),
                     actionButton(ns("clear_defaults_absenteeism"), "Clear All Values", class = "btn-warning btn-sm"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Absenteeism Parameters (We Care Hospital Example)",
                     numericInput(ns("absenteeism_total_employees"), "Total Employees", value = 3000, min = 100, max = 10000),
                     numericInput(ns("absenteeism_hours_lost"), "Total Hours Lost Due to Absenteeism", value = 88200, min = 100, max = 1000000),
                     numericInput(ns("weighted_avg_hourly_wage"), "Weighted Average Hourly Wage", value = 25.63, min = 10, max = 100),
                     numericInput(ns("benefits_percentage"), "Benefits Percentage", value = 0.39, min = 0, max = 1, step = 0.01),
                     numericInput(ns("supervisor_hourly_wage"), "Supervisor Hourly Wage", value = 31.79, min = 20, max = 100),
                     numericInput(ns("supervisor_hours_per_week"), "Supervisor Hours per Week on Absence Management", value = 3.4, min = 0, max = 20, step = 0.1),
                     numericInput(ns("num_supervisors"), "Number of Supervisors", value = 100, min = 1, max = 1000),
                     width = 6
                   ),
                   box(
                     title = "Additional Costs",
                     numericInput(ns("substitute_employee_costs"), "Substitute Employee Costs", value = 385000, min = 0, max = 1000000),
                     numericInput(ns("productivity_loss"), "Productivity Loss", value = 400000, min = 0, max = 1000000),
                     numericInput(ns("hours_per_week"), "Hours per Week", value = 40, min = 20, max = 60),
                     numericInput(ns("weeks_per_year"), "Weeks per Year", value = 49, min = 40, max = 52),
                     numericInput(ns("working_days_per_year"), "Working Days per Year", value = 245, min = 200, max = 300),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Calculate Absenteeism Costs",
                     actionButton(ns("calculate_absenteeism"), "Calculate Absenteeism Costs", class = "btn-primary btn-lg", style = "width: 100%;"),
                     width = 12
                   )
                 ),
                 conditionalPanel(
                   condition = sprintf("input['%s'] > 0", ns('calculate_absenteeism')),
                   fluidRow(
                     box(
                       title = "Absenteeism Cost Flow Analysis",
                       plotlyOutput(ns("absenteeism_sankey"), height = "auto"),
                       width = 12
                     )
                   ),
                   fluidRow(
                     box(
                       title = "12-Step Absenteeism Cost Calculation",
                       valueBoxOutput(ns("total_absenteeism_cost"), width = 12),
                       valueBoxOutput(ns("absenteeism_cost_per_employee"), width = 12),
                       valueBoxOutput(ns("absenteeism_rate"), width = 12),
                       DTOutput(ns("absenteeism_steps_table")),
                       width = 12
                     )
                   )
                 )
        ),
        tabPanel("Human Capital ROI",
                 fluidRow(
                   box(
                     title = "Export Human Capital ROI Report",
                     downloadButton(ns("export_hcroi_pdf"), "Export HC ROI Report (PDF)", class = "btn-success"),
                     p("Generate a detailed PDF report of your Human Capital ROI analysis with academic references"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Quick Start",
                     p("Click 'Clear All Values' to start with blank inputs for your own analysis."),
                     actionButton(ns("clear_defaults_hcroi"), "Clear All Values", class = "btn-warning btn-sm"),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Financial Parameters",
                     numericInput(ns("total_revenue"), "Total Revenue ($)", value = 100000000, min = 1000000, max = 1000000000),
                     numericInput(ns("total_expenses"), "Total Expenses ($)", value = 80000000, min = 1000000, max = 1000000000),
                     numericInput(ns("payroll_benefits"), "Payroll and Benefits ($)", value = 24000000, min = 1000000, max = 100000000),
                     numericInput(ns("contingent_costs"), "Contingent Costs ($)", value = 3750000, min = 0, max = 50000000),
                     width = 6
                   ),
                   box(
                     title = "Workforce Parameters",
                     numericInput(ns("total_employees"), "Total Employees (FTEs)", value = 500, min = 10, max = 10000),
                     numericInput(ns("contingent_ftes"), "Contingent Workers (FTEs)", value = 100, min = 0, max = 5000),
                     fluidRow(
                       column(10, numericInput(ns("absence_costs"), "Absence Costs ($)", value = 200000, min = 0, max = 10000000)),
                       column(2, checkboxInput(ns("use_absenteeism_costs"), "Use from Absenteeism Calculator", value = FALSE))
                     ),
                     fluidRow(
                       column(10, numericInput(ns("turnover_costs"), "Turnover Costs ($)", value = 3600000, min = 0, max = 50000000)),
                       column(2, checkboxInput(ns("use_turnover_costs"), "Use from Turnover Calculator", value = FALSE))
                     ),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Calculate Human Capital Metrics",
                     actionButton(ns("calculate_roi"), "Calculate Human Capital ROI", class = "btn-success btn-lg", style = "width: 100%;"),
                     width = 12
                   )
                 ),
                 conditionalPanel(
                   condition = sprintf("input['%s'] > 0", ns('calculate_roi')),
                   fluidRow(
                     box(
                       title = "Human Capital ROI Analysis",
                       plotlyOutput(ns("hc_roi_analysis_plot"), height = "auto"),
                       width = 12
                     )
                   ),
                   fluidRow(
                     box(
                       title = "Human Capital Metrics Results",
                       valueBoxOutput(ns("hcrf_result"), width = 6),
                       valueBoxOutput(ns("hccf_result"), width = 6),
                       valueBoxOutput(ns("hcva_result"), width = 6),
                       valueBoxOutput(ns("hcroi_result"), width = 6),
                       width = 12
                     )
                   ),
                   fluidRow(
                     box(
                       title = "Detailed Calculations",
                       DTOutput(ns("hc_calculations_table")),
                       width = 12
                     )
                   )
                 )
        )
      )
    )
  )
}

# Enhanced Server Component for HC ROI Module
enhanced_hc_roi_server <- function(id, user_name = "Student Analysis") {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values
    turnover_costs <- reactiveVal(NULL)
    absenteeism_costs <- reactiveVal(NULL)
    roi_data <- reactiveVal(NULL)
    
    # Function to clear all default values
    clear_all_defaults <- function() {
      # Clear turnover defaults
      updateNumericInput(session, "turnover_total_employees", value = NA)
      updateNumericInput(session, "turnover_rate", value = NA)
      updateNumericInput(session, "hr_specialist_wage", value = NA)
      updateNumericInput(session, "weighted_avg_pay", value = NA)
      updateNumericInput(session, "separation_pay_weeks", value = NA)
      updateNumericInput(session, "unemployment_tax_rate", value = NA)
      updateNumericInput(session, "base_unemployment_rate", value = NA)
      updateNumericInput(session, "avg_weeks_before_turnover", value = NA)
      updateNumericInput(session, "job_availability_fees", value = NA)
      updateNumericInput(session, "job_availability_hours", value = NA)
      updateNumericInput(session, "pre_employment_admin_hours", value = NA)
      updateNumericInput(session, "candidates_per_position", value = NA)
      updateNumericInput(session, "test_materials_cost", value = NA)
      updateNumericInput(session, "test_scoring_cost", value = NA)
      updateNumericInput(session, "drug_test_cost", value = NA)
      updateNumericInput(session, "dept_rep_rate", value = NA)
      updateNumericInput(session, "meetings_per_hire", value = NA)
      updateNumericInput(session, "travel_per_candidate", value = NA)
      updateNumericInput(session, "moving_per_hire", value = NA)
      updateNumericInput(session, "post_employment_hours", value = NA)
      updateNumericInput(session, "medical_examiner_rate", value = NA)
      updateNumericInput(session, "medical_supplies_cost", value = NA)
      updateNumericInput(session, "literature_cost", value = NA)
      updateNumericInput(session, "orientation_hours", value = NA)
      updateNumericInput(session, "trainee_rate", value = NA)
      updateNumericInput(session, "training_hours", value = NA)
      updateNumericInput(session, "instructor_rate", value = NA)
      updateNumericInput(session, "training_sessions", value = NA)
      updateNumericInput(session, "training_attribution", value = NA)
      updateNumericInput(session, "experienced_employee_rate", value = NA)
      updateNumericInput(session, "productivity_reduction", value = NA)
      updateNumericInput(session, "trainees_per_supervisor", value = NA)
      updateNumericInput(session, "performance_difference", value = NA)
      
      # Clear absenteeism defaults
      updateNumericInput(session, "absenteeism_total_employees", value = NA)
      updateNumericInput(session, "absenteeism_hours_lost", value = NA)
      updateNumericInput(session, "weighted_avg_hourly_wage", value = NA)
      updateNumericInput(session, "benefits_percentage", value = NA)
      updateNumericInput(session, "supervisor_hourly_wage", value = NA)
      updateNumericInput(session, "supervisor_hours_per_week", value = NA)
      updateNumericInput(session, "num_supervisors", value = NA)
      updateNumericInput(session, "substitute_employee_costs", value = NA)
      updateNumericInput(session, "productivity_loss", value = NA)
      updateNumericInput(session, "hours_per_week", value = NA)
      updateNumericInput(session, "weeks_per_year", value = NA)
      updateNumericInput(session, "working_days_per_year", value = NA)
      
      # Clear HC ROI defaults
      updateNumericInput(session, "total_revenue", value = NA)
      updateNumericInput(session, "total_expenses", value = NA)
      updateNumericInput(session, "payroll_benefits", value = NA)
      updateNumericInput(session, "contingent_costs", value = NA)
      updateNumericInput(session, "total_employees", value = NA)
      updateNumericInput(session, "contingent_ftes", value = NA)
      updateNumericInput(session, "absence_costs", value = NA)
      updateNumericInput(session, "turnover_costs", value = NA)
    }
    
    # Clear defaults functionality
    observeEvent(input$clear_defaults, {
      clear_all_defaults()
      showNotification("All values cleared. You can now enter your own parameters.", type = "warning")
    })
    
    observeEvent(input$clear_defaults_absenteeism, {
      clear_all_defaults()
      showNotification("All values cleared. You can now enter your own parameters.", type = "warning")
    })
    
    observeEvent(input$clear_defaults_hcroi, {
      clear_all_defaults()
      showNotification("All values cleared. You can now enter your own parameters.", type = "warning")
    })
    
    # Enhanced turnover cost calculation based on teaching materials (Wee Care Children's Hospital)
    calculate_turnover_costs <- function() {
      total_employees <- input$turnover_total_employees
      turnover_rate <- input$turnover_rate / 100
      employees_turning_over <- total_employees * turnover_rate
      hr_specialist_wage <- input$hr_specialist_wage
      weighted_avg_pay <- input$weighted_avg_pay
      
      # SEPARATION COSTS
      # S1: Exit Interview
      interviewer_time <- (1 * hr_specialist_wage * employees_turning_over) # 1 hour total (15 min prep + 45 min interview)
      terminating_employee_time <- (0.75 * weighted_avg_pay * employees_turning_over) # 45 minutes
      s1_exit_interview <- interviewer_time + terminating_employee_time
      
      # S2: Administrative Functions
      s2_admin_functions <- 1 * hr_specialist_wage * employees_turning_over # 1 hour per employee
      
      # S3: Separation Pay
      separation_pay_per_employee <- weighted_avg_pay * 40 * input$separation_pay_weeks # 40 hours per week
      s3_separation_pay <- separation_pay_per_employee * employees_turning_over
      
      # S4: Unemployment Tax
      penalty_rate <- (input$unemployment_tax_rate - input$base_unemployment_rate) / 100
      penalty_cost <- penalty_rate * 10000 * (total_employees + employees_turning_over)
      additional_tax <- (input$unemployment_tax_rate / 100) * 10000 * employees_turning_over
      s4_unemployment_tax <- penalty_cost + additional_tax
      
      total_separation_costs <- s1_exit_interview + s2_admin_functions + s3_separation_pay + s4_unemployment_tax
      
      # REPLACEMENT COSTS
      # R1: Communicating Job Availability
      r1_job_availability <- (input$job_availability_fees + (input$job_availability_hours * hr_specialist_wage)) * employees_turning_over
      
      # R2: Pre-Employment Administrative Functions
      r2_pre_employment_admin <- input$pre_employment_admin_hours * hr_specialist_wage * employees_turning_over
      
      # R3: Entrance Interview
      total_interviews <- employees_turning_over * input$candidates_per_position
      r3_entrance_interview <- 1 * hr_specialist_wage * total_interviews
      
      # R4: Testing
      test_cost_per_candidate <- input$test_materials_cost + input$test_scoring_cost + input$drug_test_cost
      r4_testing <- test_cost_per_candidate * total_interviews
      
      # R5: Staff Meeting
      r5_staff_meeting <- (hr_specialist_wage + input$dept_rep_rate) * (employees_turning_over * input$meetings_per_hire)
      
      # R6: Travel/Moving Expenses
      r6_travel_moving <- (input$travel_per_candidate * total_interviews) + (input$moving_per_hire * employees_turning_over)
      
      # R7: Post-Employment Information
      r7_post_employment <- input$post_employment_hours * hr_specialist_wage * employees_turning_over
      
      # R8: Medical Examinations (in-house)
      r8_medical_exams <- ((input$medical_examiner_rate * 1) + input$medical_supplies_cost) * employees_turning_over
      
      total_replacement_costs <- r1_job_availability + r2_pre_employment_admin + r3_entrance_interview + 
                                r4_testing + r5_staff_meeting + r6_travel_moving + r7_post_employment + r8_medical_exams
      
      # TRAINING COSTS
      # T1: Informational Literature and Orientation
      literature_cost <- input$literature_cost * employees_turning_over
      orientation_hours <- input$orientation_hours
      trainee_rate <- input$trainee_rate
      orientation_cost <- orientation_hours * trainee_rate * employees_turning_over
      hr_orientation_cost <- 10 * 16 * hr_specialist_wage
      t1_orientation <- literature_cost + orientation_cost + hr_orientation_cost
      
      # T2: Formal Training Program
      training_hours <- input$training_hours
      instructor_rate <- input$instructor_rate
      training_sessions <- input$training_sessions
      training_attribution <- input$training_attribution
      instructor_cost <- training_hours * instructor_rate * training_sessions * training_attribution
      trainee_training_cost <- trainee_rate * employees_turning_over * training_hours
      t2_formal_training <- instructor_cost + trainee_training_cost
      
      # T3: On-the-Job Training
      experienced_employee_rate <- input$experienced_employee_rate
      productivity_reduction <- input$productivity_reduction
      trainees_per_supervisor <- input$trainees_per_supervisor
      supervisors_needed <- employees_turning_over / trainees_per_supervisor
      supervisor_cost <- training_hours * (experienced_employee_rate * productivity_reduction * supervisors_needed)
      trainee_ojt_cost <- training_hours * (trainee_rate * employees_turning_over)
      t3_ojt <- supervisor_cost + trainee_ojt_cost
      
      total_training_costs <- t1_orientation + t2_formal_training + t3_ojt
      
      # PERFORMANCE DIFFERENCE
      performance_difference <- input$performance_difference
      
      # TOTAL TURNOVER COST
      total_turnover_cost <- total_separation_costs + total_replacement_costs + total_training_costs + performance_difference
      cost_per_employee <- total_turnover_cost / employees_turning_over
      
      # Create detailed breakdown table
      steps_table <- data.frame(
        Component = c(
          "S1: Exit Interview",
          "S2: Administrative Functions", 
          "S3: Separation Pay",
          "S4: Unemployment Tax",
          "Total Separation Costs",
          "R1: Job Availability",
          "R2: Pre-Employment Admin",
          "R3: Entrance Interview",
          "R4: Testing",
          "R5: Staff Meeting",
          "R6: Travel/Moving",
          "R7: Post-Employment Info",
          "R8: Medical Exams",
          "Total Replacement Costs",
          "T1: Orientation",
          "T2: Formal Training",
          "T3: On-the-Job Training",
          "Total Training Costs",
          "Performance Difference",
          "TOTAL TURNOVER COST"
        ),
        Calculation = c(
          paste0("Interviewer: 1 hr × $", hr_specialist_wage, " × ", employees_turning_over, " = $", format(interviewer_time, big.mark = ",", scientific = FALSE), " + Employee: 0.75 hr × $", weighted_avg_pay, " × ", employees_turning_over, " = $", format(terminating_employee_time, big.mark = ",", scientific = FALSE)),
          paste0("1 hr × $", hr_specialist_wage, " × ", employees_turning_over, " = $", format(s2_admin_functions, big.mark = ",", scientific = FALSE)),
          paste0("$", weighted_avg_pay, " × 40 hr × ", input$separation_pay_weeks, " weeks × ", employees_turning_over, " = $", format(s3_separation_pay, big.mark = ",", scientific = FALSE)),
          paste0("Penalty: ", input$unemployment_tax_rate, "% - ", input$base_unemployment_rate, "% = ", penalty_rate*100, "% × $10,000 × ", total_employees + employees_turning_over, " = $", format(penalty_cost, big.mark = ",", scientific = FALSE), " + Additional: ", input$unemployment_tax_rate, "% × $10,000 × ", employees_turning_over, " = $", format(additional_tax, big.mark = ",", scientific = FALSE)),
          paste0("$", format(s1_exit_interview, big.mark = ",", scientific = FALSE), " + $", format(s2_admin_functions, big.mark = ",", scientific = FALSE), " + $", format(s3_separation_pay, big.mark = ",", scientific = FALSE), " + $", format(s4_unemployment_tax, big.mark = ",", scientific = FALSE)),
          paste0("($", input$job_availability_fees, " + ", input$job_availability_hours, " hr × $", hr_specialist_wage, ") × ", employees_turning_over, " = $", format(r1_job_availability, big.mark = ",", scientific = FALSE)),
          paste0(input$pre_employment_admin_hours, " hr × $", hr_specialist_wage, " × ", employees_turning_over, " = $", format(r2_pre_employment_admin, big.mark = ",", scientific = FALSE)),
          paste0("1 hr × $", hr_specialist_wage, " × ", total_interviews, " candidates = $", format(r3_entrance_interview, big.mark = ",", scientific = FALSE)),
          paste0("$", input$test_materials_cost, " + $", input$test_scoring_cost, " + $", input$drug_test_cost, " = $", format(r4_testing, big.mark = ",", scientific = FALSE)),
          paste0("($", hr_specialist_wage, " + $", input$dept_rep_rate, ") × ", employees_turning_over, "/", input$meetings_per_hire, " meetings = $", format(r5_staff_meeting, big.mark = ",", scientific = FALSE)),
          paste0("$", input$travel_per_candidate, " × ", total_interviews, " + $", input$moving_per_hire, " × ", employees_turning_over, " = $", format(r6_travel_moving, big.mark = ",", scientific = FALSE)),
          paste0("2 hr × $", hr_specialist_wage, " × ", employees_turning_over, " = $", format(r7_post_employment, big.mark = ",", scientific = FALSE)),
          paste0("($", input$medical_examiner_rate, " + $", input$medical_supplies_cost, ") × ", employees_turning_over, " = $", format(r8_medical_exams, big.mark = ",", scientific = FALSE)),
          paste0("$", format(r1_job_availability, big.mark = ",", scientific = FALSE), " + $", format(r2_pre_employment_admin, big.mark = ",", scientific = FALSE), " + $", format(r3_entrance_interview, big.mark = ",", scientific = FALSE), " + $", format(r4_testing, big.mark = ",", scientific = FALSE), " + $", format(r5_staff_meeting, big.mark = ",", scientific = FALSE), " + $", format(r6_travel_moving, big.mark = ",", scientific = FALSE), " + $", format(r7_post_employment, big.mark = ",", scientific = FALSE), " + $", format(r8_medical_exams, big.mark = ",", scientific = FALSE)),
          paste0("Literature: $", input$literature_cost, " × ", employees_turning_over, " + Orientation: ", input$orientation_hours, " hr × $", input$trainee_rate, " × ", employees_turning_over, " + HR: 10 × 16 hr × $", hr_specialist_wage, " = $", format(t1_orientation, big.mark = ",", scientific = FALSE)),
          paste0("Instructor: ", input$training_hours, " hr × $", input$instructor_rate, " × 10 sessions × 0.5 + Trainee: $", input$trainee_rate, " × ", employees_turning_over, " × ", input$training_hours, " = $", format(t2_formal_training, big.mark = ",", scientific = FALSE)),
          paste0(input$training_hours, " hr × ($", input$experienced_employee_rate, " × 0.5 × ", supervisors_needed, " supervisors + $", input$trainee_rate, " × ", employees_turning_over, " trainees) = $", format(t3_ojt, big.mark = ",", scientific = FALSE)),
          paste0("$", format(t1_orientation, big.mark = ",", scientific = FALSE), " + $", format(t2_formal_training, big.mark = ",", scientific = FALSE), " + $", format(t3_ojt, big.mark = ",", scientific = FALSE)),
          paste0("Fixed cost: $", format(performance_difference, big.mark = ",", scientific = FALSE)),
          paste0("$", format(total_separation_costs, big.mark = ",", scientific = FALSE), " + $", format(total_replacement_costs, big.mark = ",", scientific = FALSE), " + $", format(total_training_costs, big.mark = ",", scientific = FALSE), " + $", format(performance_difference, big.mark = ",", scientific = FALSE))
        ),
        Cost = c(
          s1_exit_interview,
          s2_admin_functions,
          s3_separation_pay,
          s4_unemployment_tax,
          total_separation_costs,
          r1_job_availability,
          r2_pre_employment_admin,
          r3_entrance_interview,
          r4_testing,
          r5_staff_meeting,
          r6_travel_moving,
          r7_post_employment,
          r8_medical_exams,
          total_replacement_costs,
          t1_orientation,
          t2_formal_training,
          t3_ojt,
          total_training_costs,
          performance_difference,
          total_turnover_cost
        )
      )
      
      return(list(
        total_cost = total_turnover_cost,
        cost_per_employee = cost_per_employee,
        turnover_rate = input$turnover_rate,
        steps_table = steps_table,
        total_separation_costs = total_separation_costs,
        total_replacement_costs = total_replacement_costs,
        total_training_costs = total_training_costs,
        performance_difference = performance_difference,
        # Individual separation cost components (S1-S4)
        exit_interview_costs = s1_exit_interview,
        administrative_costs = s2_admin_functions,
        separation_pay = s3_separation_pay,
        unemployment_tax = s4_unemployment_tax,
        # Individual replacement cost components (R1-R8)
        job_availability_costs = r1_job_availability,
        pre_employment_admin = r2_pre_employment_admin,
        entrance_interview_costs = r3_entrance_interview,
        testing_costs = r4_testing,
        staff_meeting_costs = r5_staff_meeting,
        travel_moving_costs = r6_travel_moving,
        post_employment_info = r7_post_employment,
        medical_exam_costs = r8_medical_exams,
        # Individual training cost components (T1-T3)
        orientation_costs = t1_orientation,
        formal_training_costs = t2_formal_training,
        ojt_costs = t3_ojt
      ))
    }
    
    # Enhanced absenteeism cost calculation with 12-step detailed breakdown
    calculate_absenteeism_costs <- function() {
      total_employees <- input$absenteeism_total_employees
      hours_lost <- input$absenteeism_hours_lost
      weighted_avg_hourly_wage <- input$weighted_avg_hourly_wage
      benefits_percentage <- input$benefits_percentage
      supervisor_hourly_wage <- input$supervisor_hourly_wage
      supervisor_hours_per_week <- input$supervisor_hours_per_week
      num_supervisors <- input$num_supervisors
      substitute_employee_costs <- input$substitute_employee_costs
      productivity_loss <- input$productivity_loss
      hours_per_week <- input$hours_per_week
      weeks_per_year <- input$weeks_per_year
      working_days_per_year <- input$working_days_per_year
      
      # Step 1: Calculate Total Scheduled Hours
      total_scheduled_hours <- total_employees * hours_per_week * weeks_per_year
      
      # Step 2: Calculate Absenteeism Rate
      absenteeism_rate <- (hours_lost / total_scheduled_hours) * 100
      
      # Step 3: Calculate Average Annual Salary
      average_annual_salary <- weighted_avg_hourly_wage * 1960
      
      # Step 4: Calculate Benefits per Year
      benefits_per_year <- average_annual_salary * benefits_percentage
      
      # Step 5: Calculate Benefits per Week
      benefits_per_week <- benefits_per_year / weeks_per_year
      
      # Step 6: Calculate Benefits per Hour
      benefits_per_hour <- round(benefits_per_week / hours_per_week, 1)
      
      # Step 7: Calculate Total Compensation per Hour
      total_compensation_per_hour <- weighted_avg_hourly_wage + benefits_per_hour
      
      # Step 8: Calculate Total Compensation Lost
      total_compensation_lost <- hours_lost * total_compensation_per_hour
      
      # Step 9: Calculate Supervisor Hours Lost
      supervisor_hours_lost <- (supervisor_hours_per_week / 5) * num_supervisors * working_days_per_year
      
      # Step 10: Calculate Supervisor Benefits and Total Compensation
      supervisor_benefits <- supervisor_hourly_wage * benefits_percentage
      supervisor_total_compensation <- round(supervisor_hourly_wage + supervisor_benefits, 2)
      
      # Step 11: Calculate Total Supervisor Salary Lost
      total_supervisor_salary_lost <- round(supervisor_hours_lost * supervisor_total_compensation, 2)
      
      # Step 12: Calculate Total Absenteeism Costs
      total_absenteeism_cost <- round(total_compensation_lost + total_supervisor_salary_lost + substitute_employee_costs + productivity_loss, 2)
      cost_per_employee <- total_absenteeism_cost / total_employees
      
      # Create 12-step breakdown table
      steps_table <- data.frame(
        Step = 1:12,
        Description = c(
          "Calculate Total Scheduled Hours",
          "Calculate Absenteeism Rate",
          "Calculate Average Annual Salary",
          "Calculate Benefits per Year",
          "Calculate Benefits per Week",
          "Calculate Benefits per Hour",
          "Calculate Total Compensation per Hour",
          "Calculate Total Compensation Lost",
          "Calculate Supervisor Hours Lost",
          "Calculate Supervisor Total Compensation",
          "Calculate Total Supervisor Salary Lost",
          "Calculate Total Absenteeism Costs"
        ),
        Calculation = c(
          paste0(total_employees, " × ", hours_per_week, " × ", weeks_per_year, " = ", format(total_scheduled_hours, big.mark = ",")),
          paste0("(", format(hours_lost, big.mark = ","), " ÷ ", format(total_scheduled_hours, big.mark = ","), ") × 100 = ", round(absenteeism_rate, 2), "%"),
          paste0("$", weighted_avg_hourly_wage, " × 1,960 = $", format(average_annual_salary, big.mark = ",")),
          paste0("$", format(average_annual_salary, big.mark = ","), " × ", benefits_percentage * 100, "% = $", format(benefits_per_year, big.mark = ",")),
          paste0("$", format(benefits_per_year, big.mark = ","), " ÷ ", weeks_per_year, " = $", format(benefits_per_week, big.mark = ",")),
          paste0("$", format(benefits_per_week, big.mark = ","), " ÷ ", hours_per_week, " = $", benefits_per_hour),
          paste0("$", weighted_avg_hourly_wage, " + $", benefits_per_hour, " = $", total_compensation_per_hour),
          paste0(format(hours_lost, big.mark = ","), " × $", total_compensation_per_hour, " = $", format(total_compensation_lost, big.mark = ",")),
          paste0("(", supervisor_hours_per_week, " ÷ 5) × ", num_supervisors, " supervisors × ", working_days_per_year, " working days = ", round(supervisor_hours_lost, 1)),
          paste0("$", supervisor_hourly_wage, " + ($", supervisor_hourly_wage, " × ", benefits_percentage * 100, "%) = $", supervisor_total_compensation),
          paste0(round(supervisor_hours_lost, 1), " × $", supervisor_total_compensation, " = $", format(total_supervisor_salary_lost, big.mark = ",")),
          paste0("$", format(total_compensation_lost, big.mark = ","), " + $", format(total_supervisor_salary_lost, big.mark = ","), " + $", format(substitute_employee_costs, big.mark = ","), " + $", format(productivity_loss, big.mark = ","), " = $", format(total_absenteeism_cost, big.mark = ","))
        ),
        Result = c(
          paste0(format(total_scheduled_hours, big.mark = ","), " hours"),
          paste0(round(absenteeism_rate, 2), "%"),
          paste0("$", format(average_annual_salary, big.mark = ",")),
          paste0("$", format(benefits_per_year, big.mark = ",")),
          paste0("$", format(benefits_per_week, big.mark = ",")),
          paste0("$", benefits_per_hour),
          paste0("$", total_compensation_per_hour),
          paste0("$", format(total_compensation_lost, big.mark = ",")),
          paste0(round(supervisor_hours_lost, 1), " hours"),
          paste0("$", supervisor_total_compensation),
          paste0("$", format(total_supervisor_salary_lost, big.mark = ",")),
          paste0("$", format(total_absenteeism_cost, big.mark = ","))
        )
      )
      
      return(list(
        total_cost = total_absenteeism_cost,
        cost_per_employee = cost_per_employee,
        absenteeism_rate = absenteeism_rate,
        steps_table = steps_table,
        total_compensation_lost = total_compensation_lost,
        total_supervisor_salary_lost = total_supervisor_salary_lost,
        substitute_employee_costs = substitute_employee_costs,
        productivity_loss = productivity_loss,
        total_compensation_per_hour = total_compensation_per_hour,
        supervisor_total_compensation = supervisor_total_compensation,
        supervisor_hours_lost = supervisor_hours_lost
      ))
    }
    
    # Calculate Human Capital ROI - Comprehensive Metrics
    calculate_hc_roi <- function() {
      # Get input parameters
      total_revenue <- input$total_revenue
      total_expenses <- input$total_expenses
      payroll_benefits <- input$payroll_benefits
      contingent_costs <- input$contingent_costs
      total_employees <- input$total_employees
      contingent_ftes <- input$contingent_ftes
      absence_costs <- input$absence_costs
      turnover_costs_input <- input$turnover_costs
      
      # Calculate total FTEs
      total_ftes <- total_employees + contingent_ftes
      
      # 1. Human Capital Revenue Factor (HCRF)
      hcrf <- total_revenue / total_ftes
      
      # 2. Human Capital Cost Factor (HCCF)
      hccf <- payroll_benefits + contingent_costs + absence_costs + turnover_costs_input
      
      # 3. Human Capital Value Add (HCVA)
      # Adjusted profit measure: Revenue - (Expenses - Pay and Benefits - Contingent Costs - Absenteeism - Turnover)
      adjusted_expenses <- total_expenses - payroll_benefits - contingent_costs - absence_costs - turnover_costs_input
      adjusted_profit <- total_revenue - adjusted_expenses
      hcva <- adjusted_profit / total_ftes
      
      # 4. Human Capital Return on Investment (HCROI)
      # HCROI = (Revenue - (Expenses - Human Capital Cost Factor)) / Human Capital Cost Factor
      adjusted_expenses_for_roi <- total_expenses - hccf
      adjusted_profit_for_roi <- total_revenue - adjusted_expenses_for_roi
      hcroi <- adjusted_profit_for_roi / hccf
      
      # 5. HCROI Dollar per Employee (Fitz-enz methodology)
      # This represents the dollar return per employee invested in human capital
      hcroi_dollar_per_employee <- adjusted_profit_for_roi / total_ftes
      
      # Create detailed calculations table
      calculations_table <- data.frame(
        Metric = c(
          "Human Capital Revenue Factor (HCRF)",
          "Human Capital Cost Factor (HCCF)",
          "Human Capital Value Add (HCVA)",
          "Human Capital Return on Investment (HCROI)"
        ),
        Formula = c(
          "Revenue / Total FTEs",
          "Pay & Benefits + Contingents + Absence + Turnover",
          "(Revenue - Adjusted Expenses) / Total FTEs",
          "(Revenue - Adjusted Expenses) / HCCF"
        ),
        Calculation = c(
          paste0("$", format(total_revenue, big.mark = ",", scientific = FALSE), " / ", total_ftes, " FTEs"),
          paste0("$", format(payroll_benefits, big.mark = ",", scientific = FALSE), " + $", format(contingent_costs, big.mark = ",", scientific = FALSE), " + $", format(absence_costs, big.mark = ",", scientific = FALSE), " + $", format(turnover_costs_input, big.mark = ",", scientific = FALSE)),
          paste0("($", format(total_revenue, big.mark = ",", scientific = FALSE), " - $", format(adjusted_expenses, big.mark = ",", scientific = FALSE), ") / ", total_ftes, " FTEs"),
          paste0("$", format(adjusted_profit_for_roi, big.mark = ",", scientific = FALSE), " ÷ $", format(hccf, big.mark = ",", scientific = FALSE))
        ),
        Result = c(
          paste0("$", format(round(hcrf, 2), big.mark = ",", scientific = FALSE)),
          paste0("$", format(round(hccf, 2), big.mark = ",", scientific = FALSE)),
          paste0("$", format(round(hcva, 2), big.mark = ",", scientific = FALSE)),
          paste0("$", format(round(hcroi, 2), big.mark = ",", scientific = FALSE), " per dollar invested")
        )
      )
      
      # Create analysis data for plotting
      analysis_data <- data.frame(
        Component = c("Pay & Benefits", "Contingent Costs", "Absence Costs", "Turnover Costs"),
        Cost = c(payroll_benefits, contingent_costs, absence_costs, turnover_costs_input),
        Percentage = c(
          payroll_benefits / hccf * 100,
          contingent_costs / hccf * 100,
          absence_costs / hccf * 100,
          turnover_costs_input / hccf * 100
        )
      )
      
      return(list(
        hcrf = hcrf,
        hccf = hccf,
        hcva = hcva,
        hcroi = hcroi,
        hcroi_dollar_per_employee = hcroi_dollar_per_employee,
        calculations_table = calculations_table,
        analysis_data = analysis_data,
        total_ftes = total_ftes,
        adjusted_profit = adjusted_profit,
        adjusted_profit_for_roi = adjusted_profit_for_roi,
        # Add raw data for PDF export
        total_revenue = total_revenue,
        total_hc_costs = hccf,  # This is the same as hccf
        total_employees = total_ftes  # Using total_ftes as total employees
      ))
    }
    
    # Observers
    observeEvent(input$calculate_turnover, {
      turnover_costs(calculate_turnover_costs())
    })
    
    observeEvent(input$calculate_absenteeism, {
      absenteeism_costs(calculate_absenteeism_costs())
    })
    
    observeEvent(input$calculate_roi, {
      roi_data(calculate_hc_roi())
    })
    
    # Integration observers for automatic cost population
    observeEvent(input$use_absenteeism_costs, {
      if (input$use_absenteeism_costs && !is.null(absenteeism_costs())) {
        updateNumericInput(session, "absence_costs", value = round(absenteeism_costs()$total_cost))
        showNotification("Absenteeism costs automatically populated from calculator", type = "message")
      }
    })
    
    observeEvent(input$use_turnover_costs, {
      if (input$use_turnover_costs && !is.null(turnover_costs())) {
        updateNumericInput(session, "turnover_costs", value = round(turnover_costs()$total_cost))
        showNotification("Turnover costs automatically populated from calculator", type = "message")
      }
    })
    
    # Auto-populate when calculators are run and checkboxes are checked
    observeEvent(turnover_costs(), {
      if (!is.null(turnover_costs()) && input$use_turnover_costs) {
        updateNumericInput(session, "turnover_costs", value = round(turnover_costs()$total_cost))
      }
    })
    
    observeEvent(absenteeism_costs(), {
      if (!is.null(absenteeism_costs()) && input$use_absenteeism_costs) {
        updateNumericInput(session, "absence_costs", value = round(absenteeism_costs()$total_cost))
      }
    })
    
    # Outputs
    output$total_turnover_cost <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Total Turnover Cost",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$total_cost), big.mark = ",", scientific = FALSE)),
          "Total Turnover Cost",
          icon = icon("dollar-sign"),
          color = "red"
        )
      }
    })
    
    output$turnover_cost_per_employee <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Cost per Employee Turnover",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$cost_per_employee, 2), big.mark = ",", scientific = FALSE)),
          "Cost per Employee Turnover",
          icon = icon("user-times"),
          color = "orange"
        )
      }
    })
    
    output$turnover_rate_display <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Turnover Rate",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0(round(turnover_costs()$turnover_rate, 2), "%"),
          "Turnover Rate",
          icon = icon("percentage"),
          color = "blue"
        )
      }
    })
    
    output$separation_costs_total <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Total Separation Costs",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$total_separation_costs), big.mark = ",", scientific = FALSE)),
          "Total Separation Costs",
          icon = icon("sign-out-alt"),
          color = "red"
        )
      }
    })
    
    output$replacement_costs_total <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Total Replacement Costs",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$total_replacement_costs), big.mark = ",", scientific = FALSE)),
          "Total Replacement Costs",
          icon = icon("user-plus"),
          color = "blue"
        )
      }
    })
    
    output$training_costs_total <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Total Training Costs",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$total_training_costs), big.mark = ",", scientific = FALSE)),
          "Total Training Costs",
          icon = icon("graduation-cap"),
          color = "green"
        )
      }
    })
    
    output$performance_difference_total <- renderValueBox({
      if (is.null(turnover_costs())) {
        valueBox(
          "Click 'Calculate Turnover Costs'",
          "Performance Difference",
          icon = icon("chart-line"),
          color = "purple"
        )
      } else {
        valueBox(
          paste0("$", format(round(turnover_costs()$performance_difference), big.mark = ",", scientific = FALSE)),
          "Performance Difference",
          icon = icon("chart-line"),
          color = "purple"
        )
      }
    })
    
    output$turnover_steps_table <- renderDT({
      if (is.null(turnover_costs())) {
        datatable(
          data.frame(
            Message = "Click 'Calculate Turnover Costs' to see detailed breakdown"
          ),
          options = list(
            pageLength = 1,
            scrollX = TRUE,
            dom = 't'
          ),
          rownames = FALSE
        )
      } else {
        datatable(
          turnover_costs()$steps_table,
          options = list(
            pageLength = 25,
            scrollX = TRUE,
            dom = 't'
          ),
          rownames = FALSE
        ) %>%
          formatCurrency(columns = "Cost", currency = "$", digits = 2)
      }
    })
    
    output$turnover_math_explanations <- renderUI({
      if (is.null(turnover_costs())) {
        HTML("<h4><strong>Mathematical Explanations</strong></h4><p>Click 'Calculate Turnover Costs' to see detailed mathematical explanations.</p>")
      } else {
        HTML(paste0(
          "<h4><strong>Mathematical Explanations</strong></h4>",
          "<p><strong>Key Parameters:</strong></p>",
          "<ul>",
          "<li>Total Employees: ", input$turnover_total_employees, "</li>",
          "<li>Turnover Rate: ", input$turnover_rate, "% (", round(input$turnover_total_employees * input$turnover_rate / 100), " employees)</li>",
          "<li>HR Specialist Wage + Benefits: $", input$hr_specialist_wage, "/hour</li>",
          "<li>Weighted Average Pay + Benefits: $", input$weighted_avg_pay, "/hour</li>",
          "</ul>",
          
          "<h5><strong>Separation Costs Breakdown:</strong></h5>",
          "<p><strong>S1 - Exit Interview:</strong> Interviewer time (1 hour) + terminating employee time (0.75 hours)</p>",
          "<p><strong>S2 - Administrative Functions:</strong> 1 hour of HR specialist time per terminating employee</p>",
          "<p><strong>S3 - Separation Pay:</strong> ", input$separation_pay_weeks, " week(s) of weighted average pay (40 hours/week)</p>",
          "<p><strong>S4 - Unemployment Tax:</strong> Penalty for poor experience factor + additional tax on terminating employees</p>",
          
          "<h5><strong>Replacement Costs Breakdown:</strong></h5>",
          "<p><strong>R1 - Job Availability:</strong> $", input$job_availability_fees, " fees + ", input$job_availability_hours, " hours HR specialist time per turnover</p>",
          "<p><strong>R2 - Pre-Employment Admin:</strong> ", input$pre_employment_admin_hours, " hours HR specialist time per hire</p>",
          "<p><strong>R3 - Entrance Interview:</strong> ", input$candidates_per_position, " hours per candidate (", input$candidates_per_position, " candidates per position)</p>",
          "<p><strong>R4 - Testing:</strong> $", input$test_materials_cost, " + $", input$test_scoring_cost, " + $", input$drug_test_cost, " = $", format(input$test_materials_cost + input$test_scoring_cost + input$drug_test_cost, big.mark = ","), "</p>",
          "<p><strong>R5 - Staff Meeting:</strong> 1 meeting per 3 hires (HR specialist + department representative)</p>",
          "<p><strong>R6 - Travel/Moving:</strong> $", input$travel_per_candidate, " per candidate + $", input$moving_per_hire, " per hire</p>",
          "<p><strong>R7 - Post-Employment Info:</strong> ", input$post_employment_hours, " hours HR specialist time per new employee</p>",
          "<p><strong>R8 - Medical Exams:</strong> In-house: ", input$medical_examiner_rate, " hour examiner time + $", input$medical_supplies_cost, " supplies per exam</p>",
          
          "<h5><strong>Training Costs Breakdown:</strong></h5>",
          "<p><strong>T1 - Orientation:</strong> $", input$literature_cost, " literature + ", input$orientation_hours, " hours orientation + HR specialist time</p>",
          "<p><strong>T2 - Formal Training:</strong> ", input$training_hours, " hours training (50% attribution to turnover) + trainee time</p>",
          "<p><strong>T3 - On-the-Job Training:</strong> ", input$training_hours, " hours with experienced employee (50% productivity reduction)</p>",
          
          "<h5><strong>Performance Difference:</strong></h5>",
          "<p>Fixed cost representing difference in performance value between leavers and replacements</p>",
          
          "<h5><strong>Total Calculation:</strong></h5>",
          "<p>Total Turnover Cost = Separation Costs + Replacement Costs + Training Costs + Performance Difference</p>",
          "<p>Cost per Employee = Total Cost ÷ Number of Employees Turning Over</p>",
          
          "<h5><strong>References</strong></h5>",
          "<p><strong>Turnover Costing Methodology:</strong> Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). <em>Investing in People: Financial Impact of Human Resource Initiatives</em> (3rd ed.). Society for Human Resource Management.</p>"
        ))
      }
    })
    
    output$total_absenteeism_cost <- renderValueBox({
      if (is.null(absenteeism_costs())) {
        valueBox(
          "Click 'Calculate Absenteeism Costs'",
          "Total Absenteeism Cost",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(absenteeism_costs()$total_cost), big.mark = ",", scientific = FALSE)),
          "Total Absenteeism Cost",
          color = "yellow"
        )
      }
    })
    
    output$absenteeism_cost_per_employee <- renderValueBox({
      if (is.null(absenteeism_costs())) {
        valueBox(
          "Click 'Calculate Absenteeism Costs'",
          "Cost per Employee",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(absenteeism_costs()$cost_per_employee), big.mark = ",", scientific = FALSE)),
          "Cost per Employee",
          color = "orange"
        )
      }
    })
    
    output$absenteeism_rate <- renderValueBox({
      if (is.null(absenteeism_costs())) {
        valueBox(
          "Click 'Calculate Absenteeism Costs'",
          "Absenteeism Rate",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0(round(absenteeism_costs()$absenteeism_rate, 2), "%"),
          "Absenteeism Rate",
          color = "blue"
        )
      }
    })
    
    output$absenteeism_steps_table <- renderDT({
      if (is.null(absenteeism_costs())) {
        datatable(
          data.frame(
            Message = "Click 'Calculate Absenteeism Costs' to see 12-step breakdown"
          ),
          options = list(
            pageLength = 1,
            scrollX = TRUE,
            dom = 't'
          ),
          rownames = FALSE
        )
      } else {
        datatable(absenteeism_costs()$steps_table,
                  options = list(pageLength = 12, scrollX = TRUE, dom = 't'),
                  rownames = FALSE) %>%
          formatStyle('Step', fontWeight = 'bold')
      }
    })
    
    output$absenteeism_math_explanations <- renderUI({
      if (is.null(absenteeism_costs())) {
        HTML("<h4><strong>Mathematical Explanations</strong></h4><p>Click 'Calculate Absenteeism Costs' to see detailed mathematical explanations.</p>")
      } else {
        data <- absenteeism_costs()
        
        HTML(paste0(
          "<h4><strong>Mathematical Explanations</strong></h4>",
          
          "<h5><strong>Step 1-2: Foundation Calculations</strong></h5>",
          "<p><strong>Total Scheduled Hours:</strong> ", input$absenteeism_total_employees, " employees × ", input$hours_per_week, " hours/week × ", input$weeks_per_year, " weeks/year = ", format(data$steps_table$Result[1], big.mark = ","), "</p>",
          "<p><strong>Absenteeism Rate:</strong> (", format(input$absenteeism_hours_lost, big.mark = ","), " hours lost ÷ ", format(as.numeric(gsub(",", "", data$steps_table$Result[1])), big.mark = ","), " total hours) × 100 = ", round(data$absenteeism_rate, 2), "%</p>",
          
          "<h5><strong>Step 3-7: Employee Compensation Calculations</strong></h5>",
          "<p><strong>Average Annual Salary:</strong> $", input$weighted_avg_hourly_wage, "/hour × 1,960 hours (40 hours/week × 49 weeks) = $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[3])), big.mark = ","), "</p>",
          "<p><strong>Benefits per Year:</strong> $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[3])), big.mark = ","), " × ", input$benefits_percentage * 100, "% = $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[4])), big.mark = ","), "</p>",
          "<p><strong>Benefits per Week:</strong> $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[4])), big.mark = ","), " ÷ ", input$weeks_per_year, " weeks = $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[5])), big.mark = ","), "</p>",
          "<p><strong>Benefits per Hour:</strong> $", format(as.numeric(gsub("[$,]", "", data$steps_table$Result[5])), big.mark = ","), " ÷ ", input$hours_per_week, " hours = $", data$steps_table$Result[6], "</p>",
          "<p><strong>Total Compensation per Hour:</strong> $", input$weighted_avg_hourly_wage, " + $", data$steps_table$Result[6], " = $", data$total_compensation_per_hour, "</p>",
          
          "<h5><strong>Step 8: Total Compensation Lost</strong></h5>",
          "<p><strong>Total Compensation Lost:</strong> ", format(input$absenteeism_hours_lost, big.mark = ","), " hours × $", data$total_compensation_per_hour, "/hour = $", format(data$total_compensation_lost, big.mark = ","), "</p>",
          
          "<h5><strong>Step 9-11: Supervisor Time Calculations</strong></h5>",
          "<p><strong>Supervisor Hours Lost:</strong> (", input$supervisor_hours_per_week, " hours/week ÷ 5 days) × ", input$num_supervisors, " supervisors × ", input$working_days_per_year, " working days = ", round(data$supervisor_hours_lost, 1), " hours</p>",
          "<p><strong>Supervisor Total Compensation per Hour:</strong> $", input$supervisor_hourly_wage, " + ($", input$supervisor_hourly_wage, " × ", input$benefits_percentage * 100, "%) = $", data$supervisor_total_compensation, "</p>",
          "<p><strong>Total Supervisor Salary Lost:</strong> ", round(data$supervisor_hours_lost, 1), " hours × $", data$supervisor_total_compensation, "/hour = $", format(data$total_supervisor_salary_lost, big.mark = ","), "</p>",
          
          "<h5><strong>Step 12: Total Absenteeism Costs</strong></h5>",
          "<p><strong>Total Absenteeism Cost:</strong> $", format(data$total_compensation_lost, big.mark = ","), " (compensation lost) + $", format(data$total_supervisor_salary_lost, big.mark = ","), " (supervisor time) + $", format(data$substitute_employee_costs, big.mark = ","), " (substitute costs) + $", format(data$productivity_loss, big.mark = ","), " (productivity loss) = $", format(data$total_cost, big.mark = ","), "</p>",
          "<p><strong>Cost per Employee:</strong> $", format(data$total_cost, big.mark = ","), " ÷ ", input$absenteeism_total_employees, " employees = $", format(data$cost_per_employee, big.mark = ","), "</p>",
          
          "<h5><strong>Verification</strong></h5>",
          "<p>This calculation follows the 12-step process from the teaching materials and should match the expected result of approximately $466,400 for the We Care Hospital example.</p>",
          "<p><strong>Note:</strong> Cost per employee is calculated as Total Absenteeism Cost divided by the number of employees (3,000), per teaching materials.</p>",
          
          "<h5><strong>References</strong></h5>",
          "<p><strong>Absenteeism Costing Methodology:</strong> Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). <em>Investing in People: Financial Impact of Human Resource Initiatives</em> (3rd ed.). Society for Human Resource Management.</p>"
        ))
      }
    })
    
    # Human Capital ROI Outputs
    output$hcrf_result <- renderValueBox({
      if (is.null(roi_data())) {
        valueBox(
          "Click 'Calculate Human Capital ROI'",
          "Human Capital Revenue Factor (HCRF)",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(roi_data()$hcrf, 2), big.mark = ",", scientific = FALSE)),
          "Human Capital Revenue Factor (HCRF)",
          icon = icon("dollar-sign"),
          color = "green"
        )
      }
    })
    
    output$hccf_result <- renderValueBox({
      if (is.null(roi_data())) {
        valueBox(
          "Click 'Calculate Human Capital ROI'",
          "Human Capital Cost Factor (HCCF)",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(roi_data()$hccf, 2), big.mark = ",", scientific = FALSE)),
          "Human Capital Cost Factor (HCCF)",
          icon = icon("dollar-sign"),
          color = "red"
        )
      }
    })
    
    output$hcva_result <- renderValueBox({
      if (is.null(roi_data())) {
        valueBox(
          "Click 'Calculate Human Capital ROI'",
          "Human Capital Value Add (HCVA)",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        valueBox(
          paste0("$", format(round(roi_data()$hcva, 2), big.mark = ",", scientific = FALSE)),
          "Human Capital Value Add (HCVA)",
          icon = icon("chart-line"),
          color = "blue"
        )
      }
    })
    
    output$hcroi_result <- renderValueBox({
      if (is.null(roi_data())) {
        valueBox(
          "Click 'Calculate Human Capital ROI'",
          "Human Capital Return on Investment (HCROI)",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        color <- if(roi_data()$hcroi > 1) "green" else if(roi_data()$hcroi > 0.5) "yellow" else "red"
        valueBox(
          paste0("$", format(round(roi_data()$hcroi, 2), big.mark = ",", scientific = FALSE), " per dollar invested"),
          "Human Capital Return on Investment (HCROI)",
          icon = icon("dollar-sign"),
          color = color
        )
      }
    })
    
    output$hcroi_dollar_per_employee_result <- renderValueBox({
      if (is.null(roi_data())) {
        valueBox(
          "Click 'Calculate Human Capital ROI'",
          "HCROI Dollar per Employee",
          icon = icon("calculator"),
          color = "light-blue"
        )
      } else {
        color <- if(roi_data()$hcroi_dollar_per_employee > 0) "green" else "red"
        valueBox(
          paste0("$", format(round(roi_data()$hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE)),
          "HCROI Dollar per Employee (Fitz-enz)",
          icon = icon("dollar-sign"),
          color = color
        )
      }
    })
    
    output$hc_calculations_table <- renderDT({
      if (is.null(roi_data())) {
        datatable(
          data.frame(
            Message = "Click 'Calculate Human Capital ROI' to see detailed calculations"
          ),
          options = list(
            pageLength = 1,
            scrollX = TRUE,
            dom = 't'
          ),
          rownames = FALSE
        )
      } else {
        datatable(
          roi_data()$calculations_table,
          options = list(
            pageLength = 10,
            scrollX = TRUE,
            dom = 't'
          ),
          rownames = FALSE
        )
      }
    })
    
    output$hc_roi_analysis_plot <- renderPlotly({
      if (is.null(roi_data())) {
        # Create a placeholder plot with message
        plot_ly() %>%
          add_annotations(
            text = "Click 'Calculate Human Capital ROI' to see analysis chart",
            xref = "paper", yref = "paper",
            x = 0.5, y = 0.5,
            showarrow = FALSE,
            font = list(size = 16, color = "black")
          ) %>%
          layout(
            title = "Human Capital Cost Factor Breakdown",
            xaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            yaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            plot_bgcolor = "white",
            paper_bgcolor = "white"
          )
      } else {
        data <- roi_data()$analysis_data
        
        # Apple-style HRIS Sankey: Products/Services → Total Revenue → Net Value (first) + Human Capital Costs (second)
        # Colors: gray for revenue, red/pink for costs, green for net value
        # Use input$total_revenue, split into Products/Services (74%/26% unless user input is available)

        total_revenue <- input$total_revenue
        products_revenue <- total_revenue * 0.74
        services_revenue <- total_revenue * 0.26

        # Human capital costs
        total_cost <- sum(data$Cost)
        pay_benefits <- data$Cost[data$Component == "Pay & Benefits"]
        absence_costs <- data$Cost[data$Component == "Absence Costs"] 
        turnover_costs <- data$Cost[data$Component == "Turnover Costs"]
        contingent_costs <- data$Cost[data$Component == "Contingent Costs"]
        if (length(pay_benefits) == 0) pay_benefits <- total_cost * 0.60
        if (length(absence_costs) == 0) absence_costs <- total_cost * 0.15
        if (length(turnover_costs) == 0) turnover_costs <- total_cost * 0.20
        if (length(contingent_costs) == 0) contingent_costs <- total_cost * 0.05

        net_value <- total_revenue - total_cost
        net_value_pct <- if (total_revenue > 0) net_value / total_revenue else 0

        # Nodes: Products, Services, Total Revenue, Net Value, Total Human Capital Cost, cost categories
        nodes <- c(
          "Products", "Services", "Total Revenue", "Net Value After Human Capital Costs", "Total Human Capital Cost", "Pay & Benefits", "Absence Costs", "Turnover Costs", "Contingent Costs"
        )
        
        # Flows: Products/Services → Total Revenue → Net Value + Human Capital Costs → cost categories
        source <- c(0, 1, 2, 2, 4, 4, 4, 4)
        target <- c(2, 2, 3, 4, 5, 6, 7, 8)
        value <- c(products_revenue, services_revenue, net_value, total_cost, pay_benefits, absence_costs, turnover_costs, contingent_costs)

        # Colors: gray for revenue, red/pink for costs, green for net value
        node_colors <- c("#A0A0A0", "#C0C0C0", "#808080", "#2ECC40", "#E15759", "#FF8E8E", "#FFB3B3", "#FFD6D6", "#FFE5E5")
        link_colors <- c(
          node_colors[3],  # Products → Total Revenue (gray)
          node_colors[3],  # Services → Total Revenue (gray)
          node_colors[4],  # Total Revenue → Net Value (green)
          node_colors[5],  # Total Revenue → Total Human Capital Cost (red)
          node_colors[6],  # Total HCC → Pay & Benefits (pink)
          node_colors[7],  # Total HCC → Absence Costs (lighter pink)
          node_colors[8],  # Total HCC → Turnover Costs (lighter pink)
          node_colors[9]   # Total HCC → Contingent Costs (lightest pink)
        )

        fig <- plot_ly(
          type = "sankey",
          orientation = "h",
          node = list(
            label = nodes,
            color = node_colors,
            pad = 15,
            thickness = 28,
            line = list(color = "black", width = 0.5)
          ),
          link = list(
            source = source,
            target = target,
            value = value,
            color = link_colors
          )
        ) %>%
          layout(
            title = list(
              text = "Products & Services → Total Revenue → Net Value & Human Capital Costs",
              font = list(size = 16)
            ),
            font = list(size = 13),
            autosize = TRUE,
            margin = list(l = 50, r = 50, t = 80, b = 90),
            height = NULL,
            width = NULL
          )

        # Remove static annotation textboxes (no add_annotations)
        # Only interactive tooltips will show
        # Footnote remains for explanation
        fig <- fig %>% layout(
          annotations = list(
            list(
              x = 0.5, y = -0.09, xref = "paper", yref = "paper",
              text = "Note: 'Net Value After Human Capital Costs' is not traditional net profit. It represents the residual after all human capital costs are subtracted from revenue. Other costs (e.g., materials, taxes, etc.) are not included.",
              showarrow = FALSE, font = list(size = 11, color = "#444"),
              xanchor = "center", yanchor = "top", bgcolor = "rgba(255,255,255,0.8)", bordercolor = NA
            )
          )
        )
        
        fig
      }
    })
    
    # PDF Export Handlers
    
    # Turnover Cost Analysis PDF Export
    output$export_turnover_pdf <- downloadHandler(
      filename = function() {
        paste0("Turnover_Cost_Analysis_", user_name, "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        temp_rmd <- tempfile(fileext = ".Rmd")
        temp_logo <- tempfile(fileext = ".tex")
        
        # Get absolute path to hex image
        hex_image_path <- normalizePath("www/HCROI.png", mustWork = FALSE)
        
        # Create temporary logo chunk file
        logo_content <- paste0('
\\begin{center}
  \\includegraphics[width=0.25\\linewidth]{', hex_image_path, '}
\\end{center}
')
        writeLines(logo_content, temp_logo)
        
        # Get turnover data
        turnover_data <- turnover_costs()
        
        if (is.null(turnover_data)) {
          # Create a placeholder report if no data
          rmd_content <- paste0('---
title: "Turnover Cost Analysis Report"
author: "', user_name, '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    includes:
      before_body: "', temp_logo, '"
---

## Executive Summary

This report provides comprehensive turnover cost analysis with detailed calculations and breakdowns. The analysis follows the established methodology from Cascio, Boudreau, and Fink (2019) and incorporates separation costs, replacement costs, training costs, and performance differentials to calculate total turnover impact.

## Methodology

### Turnover Cost Components
1. **Separation Costs:** Exit interviews, administrative processing, severance
2. **Replacement Costs:** Recruitment, selection, hiring processes
3. **Training Costs:** Orientation, training, development programs
4. **Performance Differential:** Productivity loss during transition

### Calculation Framework
- **Total Turnover Cost:** Sum of all cost components
- **Cost per Employee:** Total cost divided by number of employees
- **ROI Analysis:** Return on investment for retention strategies

## Key Findings

### Cost Breakdown
- **Separation Costs:** Administrative and processing expenses
- **Replacement Costs:** Recruitment and hiring expenses
- **Training Costs:** Employee development and orientation
- **Performance Loss:** Productivity differential during transition

### Strategic Implications
- Impact of turnover on organizational performance
- Cost-benefit analysis of retention strategies
- Recommendations for reducing turnover costs

## Recommendations

1. **Retention Strategies:** Implement programs to reduce voluntary turnover
2. **Cost Monitoring:** Regular assessment of turnover costs
3. **Process Optimization:** Streamline separation and replacement processes
4. **Performance Management:** Minimize productivity loss during transitions

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
        } else {
          # Create detailed report with actual data
          rmd_content <- paste0('---
title: "Turnover Cost Analysis Report"
author: "', user_name, '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    includes:
      before_body: "', temp_logo, '"
---

## Executive Summary

This report provides comprehensive turnover cost analysis with detailed calculations and breakdowns. The analysis follows the established methodology from Cascio, Boudreau, and Fink (2019) and incorporates separation costs, replacement costs, training costs, and performance differentials to calculate total turnover impact.

## Detailed Calculations

### Total Turnover Cost: $', format(turnover_data$total_cost, big.mark = ","), '
- **Separation Costs:** $', format(turnover_data$total_separation_costs, big.mark = ","), '
- **Replacement Costs:** $', format(turnover_data$total_replacement_costs, big.mark = ","), '
- **Training Costs:** $', format(turnover_data$total_training_costs, big.mark = ","), '
- **Performance Differential:** $', format(turnover_data$performance_difference, big.mark = ","), '

### Cost per Employee: $', format(turnover_data$cost_per_employee, big.mark = ","), '

## Cost Breakdown Analysis

### Separation Costs (S1-S4)
**S1 - Exit Interview:** $', format(turnover_data$exit_interview_costs, big.mark = ","), '
- Interviewer time (15 min. prep + 45 min. interview) × $30/hr × 288 turnovers
- Terminating employee time (45 min.) × $26.11/hr × 288 turnovers

**S2 - Administrative Functions:** $', format(turnover_data$administrative_costs, big.mark = ","), '
- Time to delete each employee (1 hr.) × HR specialist pay ($30/hr) × 288 turnovers

**S3 - Separation Pay:** $', format(turnover_data$separation_pay, big.mark = ","), '
- Weighted average pay rate ($26.11) × 40 hrs/week × 288 turnovers

**S4 - Unemployment Tax:** $', format(turnover_data$unemployment_tax, big.mark = ","), '
- Additional tax due to poor experience factor (5.4% vs 5.0% base rate)
- Calculated over 18-week average employment period

### Replacement Costs (R1-R8)
**R1 - Communicating Job Availability:** $', format(turnover_data$job_availability_costs, big.mark = ","), '
- Fees and advertisements ($350) + HR specialist time (3 hrs × $30) × 288 turnovers

**R2 - Pre-Employment Administrative Functions:** $', format(turnover_data$pre_employment_admin, big.mark = ","), '
- Administrative functions (5 hrs) × HR specialist pay ($30/hr) × 288 turnovers

**R3 - Entrance Interview:** $', format(turnover_data$entrance_interview_costs, big.mark = ","), '
- Interview time (1 hr) × HR specialist pay ($30/hr) × 864 interviews (3 per hire)

**R4 - Testing:** $', format(turnover_data$testing_costs, big.mark = ","), '
- Aptitude test materials ($12) + scoring ($12) + drug test ($45) × 864 applicants

**R5 - Staff Meeting:** $', format(turnover_data$staff_meeting_costs, big.mark = ","), '
- Meeting time (1 hr) × (HR specialist $30 + department rep $42) × 96 meetings (1 per 3 hires)

**R6 - Travel/Moving Expenses:** $', format(turnover_data$travel_moving_costs, big.mark = ","), '
- Travel expenses ($95 × 864 applicants) + moving expenses ($3,000 × 288 hires)

**R7 - Post-Employment Information:** $', format(turnover_data$post_employment_info, big.mark = ","), '
- Information acquisition and dissemination (2 hrs) × HR specialist pay ($30/hr) × 288 hires

**R8 - Medical Examinations:** $', format(turnover_data$medical_exam_costs, big.mark = ","), '
- In-house exams: (1 hr × $55 + $135 supplies) × 288 exams
- OR Contracted exams: $250 × 288 exams

### Training Costs (T1-T3)
**T1 - Informational Literature and Orientation:** $', format(turnover_data$orientation_costs, big.mark = ","), '
- Literature cost ($20 × 288) + orientation time (16 hrs × $25.42 × 288) + HR time (10 × 16 × $30)

**T2 - Formal Training Program:** $', format(turnover_data$formal_training_costs, big.mark = ","), '
- Instructor time (40 hrs × $48 × 10 sessions × 0.5 attribution) + trainee time (40 hrs × $25.42 × 288)

**T3 - On-the-Job Training:** $', format(turnover_data$ojt_costs, big.mark = ","), '
- Experienced employee time (40 hrs × $35 × 0.5 productivity × 144 supervisors) + trainee time (40 hrs × $25.42 × 288)

### Performance Differential
**Performance Value Difference:** $', format(turnover_data$performance_difference, big.mark = ","), '
- Difference in performance value between leavers and replacements
- Based on compa-ratio analysis and market value comparisons

## Strategic Implications

### Financial Impact
- Direct costs of turnover on organizational budget
- Indirect costs of productivity loss
- Opportunity costs of management time

### Operational Impact
- Disruption to team dynamics and workflow
- Knowledge loss and institutional memory
- Customer service and quality impacts

## Recommendations

1. **Retention Strategies:** Implement comprehensive retention programs
2. **Cost Monitoring:** Regular tracking of turnover costs
3. **Process Optimization:** Streamline separation and replacement processes
4. **Performance Management:** Minimize productivity loss during transitions
5. **Knowledge Management:** Implement systems to preserve institutional knowledge

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
        }
        writeLines(rmd_content, temp_rmd)
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
        unlink(temp_rmd)
        unlink(temp_logo)
      }
    )

    # Absenteeism Cost Analysis PDF Export
    output$export_absenteeism_pdf <- downloadHandler(
      filename = function() {
        paste0("Absenteeism_Cost_Analysis_", user_name, "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        temp_rmd <- tempfile(fileext = ".Rmd")
        temp_logo <- tempfile(fileext = ".tex")
        
        # Get absolute path to hex image
        hex_image_path <- normalizePath("www/HCROI.png", mustWork = FALSE)
        
        # Create temporary logo chunk file
        logo_content <- paste0('
\\begin{center}
  \\includegraphics[width=0.25\\linewidth]{', hex_image_path, '}
\\end{center}
')
        writeLines(logo_content, temp_logo)
        
        # Get absenteeism data
        absenteeism_data <- absenteeism_costs()
        
        if (is.null(absenteeism_data)) {
          # Create a placeholder report if no data
          rmd_content <- paste0('---
title: "Absenteeism Cost Analysis Report"
author: "', user_name, '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    includes:
      before_body: "', temp_logo, '"
---

## Executive Summary

This report provides comprehensive absenteeism cost analysis following the 12-step methodology from Cascio, Boudreau, and Fink (2019) with detailed calculations and breakdowns.

## Detailed Calculations

### Total Absenteeism Cost: $', format(absenteeism_data$total_cost, big.mark = ","), '
- **Compensation Lost:** $', format(absenteeism_data$total_compensation_lost, big.mark = ","), '
- **Supervisor Time:** $', format(absenteeism_data$total_supervisor_salary_lost, big.mark = ","), '
- **Substitute Costs:** $', format(absenteeism_data$substitute_employee_costs, big.mark = ","), '
- **Productivity Loss:** $', format(absenteeism_data$productivity_loss, big.mark = ","), '

### Cost per Employee: $', format(absenteeism_data$cost_per_employee, big.mark = ","), '

## 12-Step Methodology Breakdown

### Step 1: Estimate Total Hours Lost to Absenteeism
- **Total Employees:** ', input$absenteeism_total_employees, '
- **Hours Lost:** ', format(input$absenteeism_hours_lost, big.mark = ","), ' hours
- **Hours per Week:** ', input$hours_per_week, ' hours
- **Weeks per Year:** ', input$weeks_per_year, ' weeks
- **Total Scheduled Hours:** ', format(input$absenteeism_total_employees * input$hours_per_week * input$weeks_per_year, big.mark = ","), ' hours
- **Absenteeism Rate:** ', round((input$absenteeism_hours_lost / (input$absenteeism_total_employees * input$hours_per_week * input$weeks_per_year)) * 100, 2), '%

### Step 2: Compensation for Absent Employees\' Time
- **Weighted Average Hourly Wage:** $', input$weighted_avg_hourly_wage, '/hour
- **Calculation:** Based on occupational group breakdown (Blue Collar, Clerical, Management/Professional)

### Step 3: Benefits for Absent Employees
- **Average Annual Salary:** $', input$weighted_avg_hourly_wage, ' × 1,960 = $', format(input$weighted_avg_hourly_wage * 1960, big.mark = ","), '
- **Benefits Percentage:** ', input$benefits_percentage * 100, '%
- **Annual Benefits per Employee:** $', format(input$weighted_avg_hourly_wage * 1960, big.mark = ","), ' × ', input$benefits_percentage * 100, '% = $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage, big.mark = ","), '
- **Weekly Benefits per Employee:** $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage, big.mark = ","), ' ÷ ', input$weeks_per_year, ' = $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage / input$weeks_per_year, big.mark = ","), '
- **Benefits per Hour:** $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage / input$weeks_per_year, big.mark = ","), ' ÷ ', input$hours_per_week, ' = $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage / input$weeks_per_year / input$hours_per_week, big.mark = ","), '

### Step 4: Total Compensation for Absent Employees\' Time
- **Total Compensation per Hour:** $', input$weighted_avg_hourly_wage, ' + $', format(input$weighted_avg_hourly_wage * 1960 * input$benefits_percentage / input$weeks_per_year / input$hours_per_week, big.mark = ","), ' = $', format(absenteeism_data$total_compensation_per_hour, big.mark = ","), '

### Step 5: Total Compensation Cost for All Absent Employees
- **Total Compensation Lost:** ', format(input$absenteeism_hours_lost, big.mark = ","), ' hours × $', format(absenteeism_data$total_compensation_per_hour, big.mark = ","), ' = $', format(absenteeism_data$total_compensation_lost, big.mark = ","), '

### Step 6: Supervisory Time Spent on Absence Management
- **Supervisor Hours per Week:** ', input$supervisor_hours_per_week, ' hours
- **Hours per Day:** ', input$supervisor_hours_per_week, ' ÷ 5 = ', input$supervisor_hours_per_week / 5, ' hours/day
- **Number of Supervisors:** ', input$num_supervisors, '
- **Working Days per Year:** ', input$working_days_per_year, ' days
- **Total Supervisor Hours Lost:** ', input$supervisor_hours_per_week / 5, ' × ', input$num_supervisors, ' × ', input$working_days_per_year, ' = ', format(absenteeism_data$supervisor_hours_lost, big.mark = ","), ' hours

### Step 7: Pay Level for Supervisors
- **Supervisor Hourly Wage:** $', input$supervisor_hourly_wage, '/hour
- **Benefits Percentage:** ', input$benefits_percentage * 100, '%
- **Supervisor Benefits per Hour:** $', input$supervisor_hourly_wage, ' × ', input$benefits_percentage * 100, '% = $', format(input$supervisor_hourly_wage * input$benefits_percentage, big.mark = ","), '
- **Total Supervisor Compensation per Hour:** $', input$supervisor_hourly_wage, ' + $', format(input$supervisor_hourly_wage * input$benefits_percentage, big.mark = ","), ' = $', format(absenteeism_data$supervisor_total_compensation, big.mark = ","), '

### Step 8: Total Supervisor Paid Time Spent on Absence
- **Total Supervisor Salary Lost:** ', format(absenteeism_data$supervisor_hours_lost, big.mark = ","), ' hours × $', format(absenteeism_data$supervisor_total_compensation, big.mark = ","), ' = $', format(absenteeism_data$total_supervisor_salary_lost, big.mark = ","), '

### Step 9: Costs of Substitute Employees
- **Substitute Employee Costs:** $', format(input$substitute_employee_costs, big.mark = ","), '

### Step 10: Costs of Reduced Quantity or Quality of Work Outputs
- **Productivity Loss:** $', format(input$productivity_loss, big.mark = ","), '

### Step 11: Total Absenteeism Costs
- **Total Cost:** $', format(absenteeism_data$total_compensation_lost, big.mark = ","), ' + $', format(absenteeism_data$total_supervisor_salary_lost, big.mark = ","), ' + $', format(input$substitute_employee_costs, big.mark = ","), ' + $', format(input$productivity_loss, big.mark = ","), ' = $', format(absenteeism_data$total_cost, big.mark = ","), '

### Step 12: Total Costs per Employee per Year
- **Cost per Employee:** $', format(absenteeism_data$total_cost, big.mark = ","), ' ÷ ', input$absenteeism_total_employees, ' = $', format(absenteeism_data$cost_per_employee, big.mark = ","), '

## Strategic Implications

### Financial Impact
- Direct costs of absenteeism on organizational budget
- Indirect costs of reduced productivity
- Opportunity costs of management time

### Operational Impact
- Disruption to workflow and team dynamics
- Quality and customer service impacts
- Resource allocation challenges

## Recommendations

1. **Attendance Management:** Implement comprehensive attendance programs
2. **Cost Monitoring:** Regular tracking of absenteeism costs
3. **Process Optimization:** Streamline absence management processes
4. **Performance Management:** Address root causes of absenteeism
5. **Prevention Programs:** Implement wellness and engagement initiatives

## References

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
        }
        writeLines(rmd_content, temp_rmd)
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
        unlink(temp_rmd)
        unlink(temp_logo)
      }
    )

    # Human Capital ROI PDF Export
    output$export_hcroi_pdf <- downloadHandler(
      filename = function() {
        paste0("Human_Capital_ROI_Analysis_", user_name, "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        temp_rmd <- tempfile(fileext = ".Rmd")
        temp_logo <- tempfile(fileext = ".tex")
        
        # Get absolute path to hex image
        hex_image_path <- normalizePath("www/HCROI.png", mustWork = FALSE)
        
        # Create temporary logo chunk file
        logo_content <- paste0('
\\begin{center}
  \\includegraphics[width=0.25\\linewidth]{', hex_image_path, '}
\\end{center}
')
        writeLines(logo_content, temp_logo)
        
        # Get ROI data
        roi_data <- roi_data()
        
        if (is.null(roi_data)) {
          # Create a placeholder report if no data
          rmd_content <- paste0('---
title: "Human Capital ROI Analysis Report"
author: "', user_name, '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    includes:
      before_body: "', temp_logo, '"
---

## Executive Summary

This report provides comprehensive Human Capital Return on Investment (HCROI) analysis following the established methodology from Fitz-enz (2009). The analysis incorporates revenue factors, cost factors, value add, and ROI calculations.

## Methodology

### HCROI Components
1. **Human Capital Revenue Factor (HCRF):** Revenue per employee
2. **Human Capital Cost Factor (HCCF):** Total cost per employee
3. **Human Capital Value Add (HCVA):** Value created per employee
4. **Human Capital ROI (HCROI):** Return on human capital investment

### Calculation Framework
- **HCRF:** Total revenue divided by number of employees
- **HCCF:** Total human capital costs divided by number of employees
- **HCVA:** HCRF minus HCCF
- **HCROI:** HCRF divided by HCCF

## Key Findings

### Performance Metrics
- **Revenue Generation:** Employee contribution to top-line growth
- **Cost Efficiency:** Human capital cost optimization
- **Value Creation:** Net value added per employee
- **Investment Return:** ROI on human capital investment

### Strategic Implications
- Impact of human capital on organizational performance
- Cost-benefit analysis of HR investments
- Recommendations for optimizing human capital ROI

## Recommendations

1. **Performance Optimization:** Enhance employee productivity and engagement
2. **Cost Management:** Optimize human capital costs
3. **Investment Strategy:** Strategic allocation of HR resources
4. **Measurement Framework:** Regular assessment of HCROI metrics

## References

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
        } else {
          # Create detailed report with actual data
          # Add null checks and default values to prevent null/blank values
          safe_format <- function(value, digits = 2) {
            if (is.null(value) || is.na(value)) return("0")
            if (is.numeric(value)) {
              return(format(round(value, digits), big.mark = ",", nsmall = digits, scientific = FALSE))
            }
            return(as.character(value))
          }
          
          safe_format_currency <- function(value, digits = 2) {
            if (is.null(value) || is.na(value)) return("$0.00")
            return(paste0("$", format(round(value, digits), big.mark = ",", nsmall = digits, scientific = FALSE)))
          }
          
          safe_format_percent <- function(value, digits = 2) {
            if (is.null(value) || is.na(value)) return("0.00%")
            return(paste0(format(round(value * 100, digits), big.mark = ",", nsmall = digits, scientific = FALSE), "%"))
          }
          
          rmd_content <- paste0('---
title: "Human Capital ROI Analysis Report"
author: "', user_name, '"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    toc: true
    toc_depth: 2
    number_sections: true
    includes:
      before_body: "', temp_logo, '"
---

## Executive Summary

This report provides comprehensive Human Capital Return on Investment (HCROI) analysis with detailed calculations and breakdowns following the established methodology from Fitz-enz (2009).

## Detailed Calculations

### Human Capital Revenue Factor (HCRF): ', safe_format_currency(roi_data$hcrf), '
- **Total Revenue:** ', safe_format_currency(roi_data$total_revenue), '
- **Number of Employees:** ', safe_format(roi_data$total_employees, 0), '

### Human Capital Cost Factor (HCCF): ', safe_format_currency(roi_data$hccf), '
- **Total Human Capital Costs:** ', safe_format_currency(roi_data$total_hc_costs), '
- **Number of Employees:** ', safe_format(roi_data$total_employees, 0), '

### Human Capital Value Add (HCVA): ', safe_format_currency(roi_data$hcva), '
- **(Revenue - Adjusted Expenses) / Total FTEs:** ', safe_format_currency(roi_data$total_revenue), ' - ', safe_format_currency(roi_data$total_revenue - roi_data$adjusted_profit), ' = ', safe_format_currency(roi_data$adjusted_profit), ' ÷ ', safe_format(roi_data$total_employees, 0), ' FTEs

### Human Capital ROI (HCROI): ', safe_format(roi_data$hcroi), ' (', safe_format_percent(roi_data$hcroi), ')
- **(Revenue - Adjusted Expenses) / HCCF:** ', safe_format_currency(roi_data$total_revenue), ' - ', safe_format_currency(roi_data$total_revenue - roi_data$adjusted_profit), ' = ', safe_format_currency(roi_data$adjusted_profit), ' ÷ ', safe_format_currency(roi_data$total_hc_costs), '

### HCROI Dollar per Employee: ', safe_format_currency(roi_data$hcroi_dollar_per_employee), '

## Cost Breakdown Analysis

### Human Capital Cost Components
- **Compensation:** Base salary and benefits
- **Training and Development:** Learning and skill development
- **Recruitment and Selection:** Hiring and onboarding costs
- **Administrative Overhead:** HR systems and processes

### Performance Metrics
- **Revenue per Employee:** HCRF indicates revenue generation efficiency
- **Cost per Employee:** HCCF indicates cost management effectiveness
- **Value Creation:** HCVA shows net value added per employee
- **Investment Return:** HCROI measures return on human capital investment

## Strategic Implications

### Financial Performance
- Impact of human capital on organizational profitability
- Cost-benefit analysis of HR investments
- Optimization opportunities for human capital costs

### Operational Performance
- Employee productivity and engagement levels
- Efficiency of HR processes and systems
- Alignment of human capital with organizational goals

## Recommendations

1. **Performance Optimization:** Enhance employee productivity and engagement
2. **Cost Management:** Optimize human capital costs while maintaining quality
3. **Investment Strategy:** Strategic allocation of HR resources based on ROI
4. **Measurement Framework:** Regular assessment of HCROI metrics
5. **Benchmarking:** Compare performance against industry standards

## References

Fitz-enz, J. (2009). *The ROI of Human Capital: Measuring the Economic Value of Employee Performance* (2nd Edition). American Management Association.

Cascio, W. F., Boudreau, J. W., & Fink, A. (2019). *Investing in People: Financial Impact of Human Resource Initiatives* (3rd ed.). Society for Human Resource Management.

---
*Report generated automatically by HRIS Analytics Suite*
')
        }
        writeLines(rmd_content, temp_rmd)
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
        unlink(temp_rmd)
        unlink(temp_logo)
      }
    )
    
    # Turnover Cost Sankey Diagram
    output$turnover_sankey <- renderPlotly({
      if (is.null(turnover_costs())) {
        # Create a placeholder plot with message
        plot_ly() %>%
          add_annotations(
            text = "Click 'Calculate Turnover Costs' to see turnover cost flow analysis",
            xref = "paper", yref = "paper",
            x = 0.5, y = 0.5,
            showarrow = FALSE,
            font = list(size = 16, color = "black")
          ) %>%
          layout(
            title = "Turnover Cost Flow Analysis",
            xaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            yaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            plot_bgcolor = "white",
            paper_bgcolor = "white"
          )
      } else {
        data <- turnover_costs()
        
        # Create detailed Sankey diagram for turnover cost breakdown
        # Structure: Total Turnover Cost → Four Main Categories → Detailed Components
        
        # Main categories
        separation_costs <- data$total_separation_costs
        replacement_costs <- data$total_replacement_costs
        training_costs <- data$total_training_costs
        performance_diff <- data$performance_difference
        total_cost <- data$total_cost
        
        # Detailed components
        # Separation components (S1-S4)
        s1_exit_interview <- data$exit_interview_costs
        s2_admin_functions <- data$administrative_costs
        s3_separation_pay <- data$separation_pay
        s4_unemployment_tax <- data$unemployment_tax
        
        # Replacement components (R1-R8)
        r1_job_availability <- data$job_availability_costs
        r2_pre_employment_admin <- data$pre_employment_admin
        r3_entrance_interview <- data$entrance_interview_costs
        r4_testing <- data$testing_costs
        r5_staff_meeting <- data$staff_meeting_costs
        r6_travel_moving <- data$travel_moving_costs
        r7_post_employment <- data$post_employment_info
        r8_medical_exams <- data$medical_exam_costs
        
        # Training components (T1-T3)
        t1_orientation <- data$orientation_costs
        t2_formal_training <- data$formal_training_costs
        t3_ojt <- data$ojt_costs
        
        # Nodes: Total → Main Categories → Detailed Components
        nodes <- c(
          # Level 0: Total
          "Total Turnover Cost",
          # Level 1: Main Categories (Performance Difference last)
          "Separation Costs", "Replacement Costs", "Training Costs", "Performance Difference",
          # Level 2: Detailed Components (organized by number)
          "S1: Exit Interview", "S2: Admin Functions", "S3: Separation Pay", "S4: Unemployment Tax",
          "R1: Job Availability", "R2: Pre-Employment Admin", "R3: Entrance Interview", "R4: Testing",
          "R5: Staff Meeting", "R6: Travel/Moving", "R7: Post-Employment", "R8: Medical Exams",
          "T1: Orientation", "T2: Formal Training", "T3: On-the-Job Training"
        )
        
        # Flows: Total → Main Categories (Performance Difference last)
        source_main <- c(0, 0, 0, 0)  # From Total Turnover Cost
        target_main <- c(1, 2, 3, 4)  # To all four main categories (Performance Difference is node 4)
        value_main <- c(separation_costs, replacement_costs, training_costs, performance_diff)
        
        # Flows: Main Categories → Detailed Components
        # Separation → S1-S4 (in order)
        source_sep <- c(1, 1, 1, 1)  # From Separation Costs
        target_sep <- c(5, 6, 7, 8)  # To S1-S4 in order
        value_sep <- c(s1_exit_interview, s2_admin_functions, s3_separation_pay, s4_unemployment_tax)
        
        # Replacement → R1-R8 (in order)
        source_rep <- c(2, 2, 2, 2, 2, 2, 2, 2)  # From Replacement Costs
        target_rep <- c(9, 10, 11, 12, 13, 14, 15, 16)  # To R1-R8 in order
        value_rep <- c(r1_job_availability, r2_pre_employment_admin, r3_entrance_interview, r4_testing,
                      r5_staff_meeting, r6_travel_moving, r7_post_employment, r8_medical_exams)
        
        # Training → T1-T3 (in order)
        source_train <- c(3, 3, 3)  # From Training Costs
        target_train <- c(17, 18, 19)  # To T1-T3 in order
        value_train <- c(t1_orientation, t2_formal_training, t3_ojt)
        
        # Performance Difference has no detailed breakdown - it's a fixed cost
        # So it doesn't flow to any detailed components
        
        # Combine all flows (excluding Performance Difference from detailed flows)
        source <- c(source_main, source_sep, source_rep, source_train)
        target <- c(target_main, target_sep, target_rep, target_train)
        value <- c(value_main, value_sep, value_rep, value_train)
        
        # Colors: red gradient for all cost categories, green for negative Performance Difference
        perf_diff_color <- if (performance_diff < 0) "#59A14F" else "#FFE5E5"
        node_colors <- c(
          "#E15759",  # Total (dark red)
          "#FF8E8E", "#FF8E8E", "#FF8E8E", perf_diff_color,  # Main categories (Performance Difference last)
          "#FFB3B3", "#FFB3B3", "#FFB3B3", "#FFB3B3",  # Separation details (lighter pink)
          "#FFCCCC", "#FFCCCC", "#FFCCCC", "#FFCCCC",  # Replacement details (lighter pink)
          "#FFCCCC", "#FFCCCC", "#FFCCCC", "#FFCCCC",  # Replacement details (lighter pink)
          "#FFE5E5", "#FFE5E5", "#FFE5E5"  # Training details (lightest pink)
        )
        
        # Link colors match destination nodes, with green for negative Performance Difference
        link_colors <- node_colors[target + 1]
        
        # Custom labels for Performance Difference
        perf_diff_label <- if (performance_diff < 0) {
          paste0("Performance Difference (Gain)")
        } else {
          "Performance Difference"
        }
        nodes[5] <- perf_diff_label  # node 4 is Performance Difference (0-based)
        
        fig <- plot_ly(
          type = "sankey",
          orientation = "h",
          node = list(
            label = nodes,
            color = node_colors,
            pad = 15,
            thickness = 28,
            line = list(color = "black", width = 0.5)
          ),
          link = list(
            source = source,
            target = target,
            value = value,
            color = link_colors
          )
        ) %>%
          layout(
            title = list(
              text = "Detailed Turnover Cost Breakdown Flow",
              font = list(size = 16)
            ),
            font = list(size = 12),
            autosize = TRUE,
            margin = list(l = 50, r = 50, t = 80, b = 90),
            height = NULL,
            width = NULL
          )
        
        # Add explanatory footnote
        fig <- fig %>% layout(
          annotations = list(
            list(
              x = 0.5, y = -0.09, xref = "paper", yref = "paper",
              text = "Note: This diagram shows the complete turnover cost breakdown from total cost through main categories (Separation, Replacement, Training, Performance) to detailed components (S1-S4, R1-R8, T1-T3). If Performance Difference is negative, it is shown as a green branch (cost offset/gain).",
              showarrow = FALSE, font = list(size = 11, color = "#444"),
              xanchor = "center", yanchor = "top", bgcolor = "rgba(255,255,255,0.8)", bordercolor = NA
            )
          )
        )
        
        fig
      }
    })
    
    # Absenteeism Cost Sankey Diagram
    output$absenteeism_sankey <- renderPlotly({
      if (is.null(absenteeism_costs())) {
        # Create a placeholder plot with message
        plot_ly() %>%
          add_annotations(
            text = "Click 'Calculate Absenteeism Costs' to see absenteeism cost flow analysis",
            xref = "paper", yref = "paper",
            x = 0.5, y = 0.5,
            showarrow = FALSE,
            font = list(size = 16, color = "black")
          ) %>%
          layout(
            title = "Absenteeism Cost Flow Analysis",
            xaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            yaxis = list(showgrid = FALSE, showticklabels = FALSE, zeroline = FALSE),
            plot_bgcolor = "white",
            paper_bgcolor = "white"
          )
      } else {
        data <- absenteeism_costs()
        
        # Create Sankey diagram for absenteeism cost breakdown
        # Structure: Total Absenteeism Cost → Four Main Categories
        
        # Get the cost components
        compensation_lost <- data$total_compensation_lost
        supervisor_salary_lost <- data$total_supervisor_salary_lost
        substitute_costs <- data$substitute_employee_costs
        productivity_loss <- data$productivity_loss
        total_cost <- data$total_cost
        
        # Nodes: Total Absenteeism Cost, Compensation Lost, Supervisor Time, Substitute Costs, Productivity Loss
        nodes <- c(
          "Total Absenteeism Cost", "Compensation Lost", "Supervisor Time", "Substitute Costs", "Productivity Loss"
        )
        
        # Flows: Total → each category
        source <- c(0, 0, 0, 0)  # From Total Absenteeism Cost
        target <- c(1, 2, 3, 4)  # To each cost category
        value <- c(compensation_lost, supervisor_salary_lost, substitute_costs, productivity_loss)
        
        # Colors: yellow for total, different shades for categories
        node_colors <- c("#F28E2C", "#FFB366", "#FFCC99", "#FFE5CC", "#FFF2E6")
        link_colors <- c(
          node_colors[2],  # Total → Compensation Lost (orange)
          node_colors[3],  # Total → Supervisor Time (lighter orange)
          node_colors[4],  # Total → Substitute Costs (lighter orange)
          node_colors[5]   # Total → Productivity Loss (lightest orange)
        )
        
        fig <- plot_ly(
          type = "sankey",
          orientation = "h",
          node = list(
            label = nodes,
            color = node_colors,
            pad = 15,
            thickness = 28,
            line = list(color = "black", width = 0.5)
          ),
          link = list(
            source = source,
            target = target,
            value = value,
            color = link_colors
          )
        ) %>%
          layout(
            title = list(
              text = "Absenteeism Cost Breakdown Flow",
              font = list(size = 16)
            ),
            font = list(size = 13),
            autosize = TRUE,
            margin = list(l = 50, r = 50, t = 80, b = 90),
            height = NULL,
            width = NULL
          )
        
        # Add explanatory footnote
        fig <- fig %>% layout(
          annotations = list(
            list(
              x = 0.5, y = -0.09, xref = "paper", yref = "paper",
              text = "Note: This diagram shows how total absenteeism costs flow into the four main cost categories: Compensation Lost, Supervisor Time, Substitute Costs, and Productivity Loss.",
              showarrow = FALSE, font = list(size = 11, color = "#444"),
              xanchor = "center", yanchor = "top", bgcolor = "rgba(255,255,255,0.8)", bordercolor = NA
            )
          )
        )
        
        fig
      }
    })
  })
}