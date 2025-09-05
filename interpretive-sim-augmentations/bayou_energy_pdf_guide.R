# Bayou Energy Services - Comprehensive PDF Guide
# Step-by-step instructions for absenteeism, turnover, and HCROI calculations

library(rmarkdown)
library(knitr)
library(DT)

# Source the working example
source("bayou_energy_working_example.R")

# Generate verification values
verification <- create_verification_values()

# Debug: Print verification object and highlight NULL/NA
cat("\n==== DEBUG: Verification Values ====" , "\n")
print(verification)
cat("\n==== NULL/NA Check ====" , "\n")
check_null_na <- function(x, prefix = "") {
  if (is.list(x)) {
    for (nm in names(x)) check_null_na(x[[nm]], paste0(prefix, nm, "."))
  } else {
    if (is.null(x) || (is.atomic(x) && any(is.na(x)))) {
      cat(prefix, ": ", x, "\n")
    }
  }
}
check_null_na(verification)
cat("==== END DEBUG ====" , "\n\n")

# Create the PDF guide
create_bayou_energy_pdf_guide <- function() {
  
  # Create temporary logo file with HCROI image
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
  
  # Create R Markdown content
  rmd_content <- paste0('
---
title: "Bayou Energy Services - Comprehensive Working Example"
subtitle: "Step-by-Step Guide for Absenteeism, Turnover, and HCROI Calculations"
author: "HR Analytics Tool"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output:
  pdf_document:
    toc: true
    toc_depth: 3
    number_sections: true
    fig_width: 7
    fig_height: 5
    latex_engine: pdflatex
    keep_tex: false
    includes:
      before_body: "', temp_logo, '"
    pandoc_args: 
      - "--pdf-engine=pdflatex"
      - "-V"
      - "geometry:margin=0.5in"
      - "-V"
      - "fontsize=10pt"
---

```{r setup, include=FALSE}
knitr::opts_chunk$set(
  echo = TRUE, 
  warning = FALSE, 
  message = FALSE,
  fig.width = 6.5,
  fig.height = 4,
  out.width = "100%",
  comment = "#>",
  tidy = TRUE,
  width.cutoff = 60
)
library(dplyr)
library(knitr)
library(DT)
source("bayou_energy_working_example.R")
verification <- create_verification_values()
```

# Executive Summary

This guide provides a comprehensive working example using **Bayou Energy Services**, a mid-sized oil and gas services company operating in South Louisiana. The example demonstrates how to calculate absenteeism costs, turnover costs, and Human Capital Return on Investment (HCROI) using realistic industry data.

## Company Profile

- **Company**: Bayou Energy Services
- **Industry**: Oil & Gas Services
- **Location**: South Louisiana
- **Total Employees**: 1,000
- **Annual Revenue**: $150,000,000
- **Annual Turnover Rate**: 18%
- **Annual Absenteeism Rate**: 3.5%

## Key Results

- **Total Absenteeism Costs**: $', format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), '
- **Total Turnover Costs**: $', format(verification$turnover$total_turnover_cost, big.mark = ","), '
- **HCROI**: $', verification$hcroi$hcroi, ' per dollar invested
- **HCROI Dollar per Employee**: $', format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), '

---

# Part A: Absenteeism Cost Calculation

## Step 1: Calculate Total Hours Lost

**Formula**: Total Employees × Absenteeism Rate × Hours per Week × Weeks per Year

**In Plain Language**: We multiply the total number of employees by the percentage of time they are absent, then by the number of hours they work per week, and finally by the number of weeks in a year. This gives us the total number of hours lost to absenteeism.

**The Calculation**:

**Step 1: Define the variables**
- Total Employees = ', verification$absenteeism$total_employees, '
- Absenteeism Rate = ', verification$absenteeism$absenteeism_rate, '% = ', verification$absenteeism$absenteeism_rate/100, '
- Hours per Week = 40
- Weeks per Year = 52

**Step 2: Apply the formula**
Total Hours Lost = Total Employees × Absenteeism Rate × Hours per Week × Weeks per Year

Total Hours Lost = ', verification$absenteeism$total_employees, ' × ', verification$absenteeism$absenteeism_rate/100, ' × 40 × 52

Total Hours Lost = ', verification$absenteeism$total_employees, ' × ', verification$absenteeism$absenteeism_rate/100 * 40 * 52, '

**Total Hours Lost = ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' hours**

**Expected Result**: ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' hours

## Step 2: Calculate Weighted Average Hourly Wage

The company has 5 employee levels with different hourly rates:

**In Plain Language**: Since different employees earn different wages, we need to calculate an average hourly wage that represents the entire workforce. We do this by multiplying each employee level hourly rate by the number of employees at that level, adding them all up, and then dividing by the total number of employees.

**The Calculation**:

**Step 1: Create the employee distribution table**

| Level | Employees | Hourly Rate | Total Pay (Employees × Rate) |
|-------|-----------|-------------|------------------------------|
| Level 1 | 400 | $26.44 | 400 × $26.44 = $10,576.00 |
| Level 2 | 300 | $36.06 | 300 × $36.06 = $10,818.00 |
| Level 3 | 200 | $46.88 | 200 × $46.88 = $9,376.00 |
| Level 4 | 80 | $60.10 | 80 × $60.10 = $4,808.00 |
| Level 5 | 20 | $76.92 | 20 × $76.92 = $1,538.40 |
| **Total** | **1,000** | | **$37,116.40** |

**Step 2: Calculate weighted average**
Weighted Average Hourly Wage = Total Pay ÷ Total Employees

Weighted Average Hourly Wage = $37,116.40 ÷ 1,000

**Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '**

**Expected Result**: $', verification$absenteeism$weighted_avg_hourly_wage, '

## Step 3: Calculate Direct Wage Costs

**Formula**: Total Hours Lost × Weighted Average Hourly Wage × (1 + Benefits Percentage)

**In Plain Language**: We multiply the total hours lost to absenteeism by the average hourly wage, and then add the cost of benefits (which is typically a percentage of wages). This gives us the direct cost of paying employees who are not working.

**The Calculation**:

**Step 1: Define the variables**
- Total Hours Lost = ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' hours
- Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '
- Benefits Percentage = ', verification$absenteeism$benefits_percentage, '% = ', verification$absenteeism$benefits_percentage/100, '

**Step 2: Apply the formula**
Direct Wage Costs = Total Hours Lost × Weighted Average Hourly Wage × (1 + Benefits Percentage)

Direct Wage Costs = ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' × $', verification$absenteeism$weighted_avg_hourly_wage, ' × (1 + ', verification$absenteeism$benefits_percentage/100, ')

Direct Wage Costs = ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' × $', verification$absenteeism$weighted_avg_hourly_wage, ' × ', 1 + verification$absenteeism$benefits_percentage/100, '

**Direct Wage Costs = $', format(verification$absenteeism$direct_wage_costs, big.mark = ","), '**

**Expected Result**: $', format(verification$absenteeism$direct_wage_costs, big.mark = ","), '

## Step 4: Calculate Supervisor Costs

**Formula**: Number of Supervisors × Hours per Week × Weeks per Year × Supervisor Hourly Wage

**In Plain Language**: Supervisors spend time managing absenteeism (tracking absences, finding replacements, etc.). We calculate this cost by multiplying the number of supervisors by the hours they spend on absence management per week, by the number of weeks in a year, and by their hourly wage.

**The Calculation**:

**Step 1: Calculate number of supervisors**
Number of Supervisors = Ceiling(Total Employees ÷ 15)
Number of Supervisors = Ceiling(', verification$absenteeism$total_employees, ' ÷ 15)
Number of Supervisors = Ceiling(', verification$absenteeism$total_employees/15, ')
**Number of Supervisors = ', verification$absenteeism$num_supervisors, '**

**Step 2: Calculate supervisor hourly wage**
Supervisor Hourly Wage = Weighted Average Hourly Wage × 1.3 (30% premium)
Supervisor Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, ' × 1.3
**Supervisor Hourly Wage = $', verification$absenteeism$supervisor_hourly_wage, '**

**Step 3: Calculate supervisor costs**
Supervisor Costs = Number of Supervisors × Hours per Week × Weeks per Year × Supervisor Hourly Wage
Supervisor Costs = ', verification$absenteeism$num_supervisors, ' × 4 × 52 × $', verification$absenteeism$supervisor_hourly_wage, '
Supervisor Costs = ', verification$absenteeism$num_supervisors * 4 * 52, ' × $', verification$absenteeism$supervisor_hourly_wage, '
**Supervisor Costs = $', format(verification$absenteeism$supervisor_costs, big.mark = ","), '**

**Expected Results**:
- Number of Supervisors: ', verification$absenteeism$num_supervisors, '
- Supervisor Hourly Wage: $', verification$absenteeism$supervisor_hourly_wage, '
- Supervisor Costs: $', format(verification$absenteeism$supervisor_costs, big.mark = ","), '

## Step 5: Calculate Substitute Employee Costs

**Formula**: Total Hours Lost × Substitute Hourly Wage (80% of regular wage)

**In Plain Language**: When employees are absent, we often need to hire temporary workers or pay overtime to cover their work. We assume substitute workers cost 80% of regular employee wages and multiply this by the total hours lost to absenteeism.

**The Calculation**:

**Step 1: Calculate substitute hourly wage**
Substitute Hourly Wage = Weighted Average Hourly Wage × 0.8 (80% of regular wage)
Substitute Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, ' × 0.8
**Substitute Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage * 0.8, '**

**Step 2: Calculate substitute costs**
Substitute Costs = Total Hours Lost × Substitute Hourly Wage
Substitute Costs = ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' × $', verification$absenteeism$weighted_avg_hourly_wage * 0.8, '
**Substitute Costs = $', format(verification$absenteeism$substitute_costs, big.mark = ","), '**

**Expected Result**: $', format(verification$absenteeism$substitute_costs, big.mark = ","), '

## Step 6: Calculate Productivity Loss

**Formula**: Direct Wage Costs × 60%

**In Plain Language**: When employees are absent, the work they would have done is often not completed, or is completed with lower quality or efficiency. We estimate this productivity loss as 60% of the direct wage costs.

**The Calculation**:

**Step 1: Apply the formula**
Productivity Loss = Direct Wage Costs × 60%
Productivity Loss = $', format(verification$absenteeism$direct_wage_costs, big.mark = ","), ' × 0.6
**Productivity Loss = $', format(verification$absenteeism$productivity_loss, big.mark = ","), '**

**Expected Result**: $', format(verification$absenteeism$productivity_loss, big.mark = ","), '

## Step 7: Calculate Total Absenteeism Costs

**Formula**: Direct Wage Costs + Supervisor Costs + Substitute Costs + Productivity Loss

**In Plain Language**: The total cost of absenteeism is the sum of all the costs we have calculated: what we pay absent employees, what supervisors spend managing absences, what we pay substitute workers, and the value of work that does not get done.

**The Calculation**:

**Step 1: Sum all cost components**
Total Absenteeism Costs = Direct Wage Costs + Supervisor Costs + Substitute Costs + Productivity Loss

Total Absenteeism Costs = $', format(verification$absenteeism$direct_wage_costs, big.mark = ","), ' + $', format(verification$absenteeism$supervisor_costs, big.mark = ","), ' + $', format(verification$absenteeism$substitute_costs, big.mark = ","), ' + $', format(verification$absenteeism$productivity_loss, big.mark = ","), '

**Total Absenteeism Costs = $', format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), '**

**Expected Result**: $', format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), '

---

# Part B: Turnover Cost Calculation

## Step 1: Calculate Number of Employees Turning Over

**Formula**: Total Employees × Turnover Rate

**In Plain Language**: We multiply the total number of employees by the percentage of employees who leave the company each year. This gives us the number of employees we need to replace.

**The Calculation**:

**Step 1: Define the variables**
- Total Employees = ', verification$turnover$total_employees, '
- Turnover Rate = ', verification$turnover$turnover_rate, '% = ', verification$turnover$turnover_rate/100, '

**Step 2: Apply the formula**
Employees Turning Over = Total Employees × Turnover Rate

Employees Turning Over = ', verification$turnover$total_employees, ' × ', verification$turnover$turnover_rate/100, '

**Employees Turning Over = ', verification$turnover$employees_turning_over, '**

**Expected Result**: ', verification$turnover$employees_turning_over, ' employees

## Step 2: Separation Costs

### S1: Exit Interview
**Formula**: (1 hour HR + 0.75 hour employee) × Number of Employees × Respective Hourly Wages

**In Plain Language**: When employees leave, HR conducts exit interviews (1 hour) and the departing employee participates (0.75 hours). We multiply these hours by the number of departing employees and their respective hourly wages to get the total cost.

**The Calculation**:

**Step 1: Define the variables**
- HR Specialist Wage = $', verification$turnover$hr_specialist_wage, '/hour
- Employees Turning Over = ', verification$turnover$employees_turning_over, '
- Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '/hour

**Step 2: Calculate HR costs**
HR Exit Interview Cost = 1 hour × HR Specialist Wage × Employees Turning Over
HR Exit Interview Cost = 1 × $', verification$turnover$hr_specialist_wage, ' × ', verification$turnover$employees_turning_over, '
HR Exit Interview Cost = $', verification$turnover$hr_specialist_wage * verification$turnover$employees_turning_over, '

**Step 3: Calculate employee costs**
Employee Exit Interview Cost = 0.75 hours × Weighted Average Hourly Wage × Employees Turning Over
Employee Exit Interview Cost = 0.75 × $', verification$absenteeism$weighted_avg_hourly_wage, ' × ', verification$turnover$employees_turning_over, '
Employee Exit Interview Cost = $', 0.75 * verification$absenteeism$weighted_avg_hourly_wage * verification$turnover$employees_turning_over, '

**Step 4: Calculate total exit interview costs**
Total Exit Interview Costs = HR Exit Interview Cost + Employee Exit Interview Cost
Total Exit Interview Costs = $', verification$turnover$hr_specialist_wage * verification$turnover$employees_turning_over, ' + $', 0.75 * verification$absenteeism$weighted_avg_hourly_wage * verification$turnover$employees_turning_over, '
**Total Exit Interview Costs = $', format(verification$turnover$s1_exit_interview, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$s1_exit_interview, big.mark = ","), '

### S2: Administrative Functions
**Formula**: 1 hour HR × Number of Employees × HR Specialist Wage

**In Plain Language**: HR staff spend time processing paperwork, updating systems, and handling administrative tasks when employees leave. We multiply 1 hour by the number of departing employees and the HR specialist hourly wage.

**The Calculation**:

**Step 1: Apply the formula**
Administrative Functions Cost = 1 hour × HR Specialist Wage × Employees Turning Over
Administrative Functions Cost = 1 × $', verification$turnover$hr_specialist_wage, ' × ', verification$turnover$employees_turning_over, '
**Administrative Functions Cost = $', format(verification$turnover$s2_admin_functions, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$s2_admin_functions, big.mark = ","), '

### S3: Separation Pay
**Formula**: 2 weeks × 40 hours × Weighted Average Hourly Wage × Number of Employees

**In Plain Language**: Many companies provide severance pay when employees leave. We calculate this as 2 weeks of pay (40 hours per week) at the average hourly wage for each departing employee.

**The Calculation**:

**Step 1: Define the variables**
- Separation Pay Weeks = ', verification$turnover$separation_pay_weeks, ' weeks
- Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '/hour
- Employees Turning Over = ', verification$turnover$employees_turning_over, '

**Step 2: Apply the formula**
Separation Pay = Weighted Average Hourly Wage × 40 hours × Separation Pay Weeks × Employees Turning Over

Separation Pay = $', verification$absenteeism$weighted_avg_hourly_wage, ' × 40 × ', verification$turnover$separation_pay_weeks, ' × ', verification$turnover$employees_turning_over, '

Separation Pay = $', verification$absenteeism$weighted_avg_hourly_wage, ' × ', 40 * verification$turnover$separation_pay_weeks * verification$turnover$employees_turning_over, '

**Separation Pay = $', format(verification$turnover$s3_separation_pay, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$s3_separation_pay, big.mark = ","), '

### S4: Unemployment Tax
**Formula**: (Penalty Rate × $10,000 × Total Employees) + (Unemployment Tax Rate × $10,000 × Employees Turning Over)

**In Plain Language**: When employees leave, companies often pay higher unemployment taxes. We calculate this as a penalty rate applied to all employees plus the unemployment tax rate applied to departing employees, using $10,000 as the taxable wage base.

**The Calculation**:

**Step 1: Define the variables**
- Unemployment Tax Rate = ', verification$turnover$unemployment_tax_rate, '% = ', verification$turnover$unemployment_tax_rate/100, '
- Base Unemployment Rate = ', verification$turnover$base_unemployment_rate, '% = ', verification$turnover$base_unemployment_rate/100, '
- Total Employees = ', verification$turnover$total_employees, '
- Employees Turning Over = ', verification$turnover$employees_turning_over, '
- Taxable Wage Base = $10,000

**Step 2: Calculate penalty rate**
Penalty Rate = (Unemployment Tax Rate - Base Unemployment Rate) ÷ 100
Penalty Rate = (', verification$turnover$unemployment_tax_rate, '% - ', verification$turnover$base_unemployment_rate, '%) ÷ 100
Penalty Rate = ', verification$turnover$unemployment_tax_rate - verification$turnover$base_unemployment_rate, '% ÷ 100
Penalty Rate = ', (verification$turnover$unemployment_tax_rate - verification$turnover$base_unemployment_rate)/100, '

**Step 3: Calculate penalty cost**
Penalty Cost = Penalty Rate × Taxable Wage Base × Total Employees
Penalty Cost = ', (verification$turnover$unemployment_tax_rate - verification$turnover$base_unemployment_rate)/100, ' × $10,000 × ', verification$turnover$total_employees, '
Penalty Cost = ', (verification$turnover$unemployment_tax_rate - verification$turnover$base_unemployment_rate)/100 * 10000 * verification$turnover$total_employees, '

**Step 4: Calculate additional tax**
Additional Tax = Unemployment Tax Rate × Taxable Wage Base × Employees Turning Over
Additional Tax = ', verification$turnover$unemployment_tax_rate/100, ' × $10,000 × ', verification$turnover$employees_turning_over, '
Additional Tax = $', verification$turnover$unemployment_tax_rate/100 * 10000 * verification$turnover$employees_turning_over, '

**Step 5: Calculate total unemployment tax**
Total Unemployment Tax = Penalty Cost + Additional Tax
Total Unemployment Tax = $', (verification$turnover$unemployment_tax_rate - verification$turnover$base_unemployment_rate)/100 * 10000 * verification$turnover$total_employees, ' + $', verification$turnover$unemployment_tax_rate/100 * 10000 * verification$turnover$employees_turning_over, '
**Total Unemployment Tax = $', format(verification$turnover$s4_unemployment_tax, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$s4_unemployment_tax, big.mark = ","), '

**Total Separation Costs**: $', format(verification$turnover$total_separation_costs, big.mark = ","), '

## Step 3: Replacement Costs

### R1: Job Availability
**Formula**: (Job Availability Fees + Job Availability Hours × HR Specialist Wage) × Number of Employees

**In Plain Language**: When posting job openings, companies pay fees for job boards and HR staff spend time writing job descriptions and posting positions.

**The Calculation**:

**Step 1: Define the variables**
- Job Availability Fees = $', verification$turnover$job_availability_fees, ' per position
- Job Availability Hours = ', verification$turnover$job_availability_hours, ' hours per position
- HR Specialist Wage = $', verification$turnover$hr_specialist_wage, '/hour
- Employees Turning Over = ', verification$turnover$employees_turning_over, '

**Step 2: Calculate cost per position**
Cost per Position = Job Availability Fees + (Job Availability Hours × HR Specialist Wage)
Cost per Position = $', verification$turnover$job_availability_fees, ' + (', verification$turnover$job_availability_hours, ' × $', verification$turnover$hr_specialist_wage, ')
Cost per Position = $', verification$turnover$job_availability_fees, ' + $', verification$turnover$job_availability_hours * verification$turnover$hr_specialist_wage, '
Cost per Position = $', verification$turnover$job_availability_fees + verification$turnover$job_availability_hours * verification$turnover$hr_specialist_wage, '

**Step 3: Calculate total job availability costs**
Total Job Availability Costs = Cost per Position × Employees Turning Over
Total Job Availability Costs = $', verification$turnover$job_availability_fees + verification$turnover$job_availability_hours * verification$turnover$hr_specialist_wage, ' × ', verification$turnover$employees_turning_over, '
**Total Job Availability Costs = $', format(verification$turnover$r1_job_availability, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$r1_job_availability, big.mark = ","), '

### R2-R8: Additional Replacement Costs
Following the same pattern for pre-employment admin, entrance interviews, testing, staff meetings, travel/moving, post-employment info, and medical exams.

**Total Replacement Costs**: $', format(verification$turnover$total_replacement_costs, big.mark = ","), '

## Step 4: Training Costs

### T1: Orientation
**Formula**: Literature Cost × Employees + Orientation Hours × Trainee Rate × Employees + HR Orientation Cost

**In Plain Language**: New employees need orientation materials, spend time in orientation sessions, and HR staff conduct these sessions. We calculate the total cost of all orientation activities.

**The Calculation**:

**Step 1: Define the variables**
- Literature Cost = $', verification$turnover$literature_cost, ' per employee
- Orientation Hours = ', verification$turnover$orientation_hours, ' hours per employee
- Trainee Rate = Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '/hour
- Employees Turning Over = ', verification$turnover$employees_turning_over, '
- HR Orientation Cost = 10 HR staff × 16 hours × HR Specialist Wage

**Step 2: Calculate literature costs**
Literature Costs = Literature Cost × Employees Turning Over
Literature Costs = $', verification$turnover$literature_cost, ' × ', verification$turnover$employees_turning_over, '
Literature Costs = $', verification$turnover$literature_cost * verification$turnover$employees_turning_over, '

**Step 3: Calculate orientation time costs**
Orientation Time Costs = Orientation Hours × Trainee Rate × Employees Turning Over
Orientation Time Costs = ', verification$turnover$orientation_hours, ' × $', verification$absenteeism$weighted_avg_hourly_wage, ' × ', verification$turnover$employees_turning_over, '
Orientation Time Costs = $', verification$turnover$orientation_hours * verification$absenteeism$weighted_avg_hourly_wage * verification$turnover$employees_turning_over, '

**Step 4: Calculate HR orientation costs**
HR Orientation Costs = 10 × 16 × HR Specialist Wage
HR Orientation Costs = 160 × $', verification$turnover$hr_specialist_wage, '
HR Orientation Costs = $', 160 * verification$turnover$hr_specialist_wage, '

**Step 5: Calculate total orientation costs**
Total Orientation Costs = Literature Costs + Orientation Time Costs + HR Orientation Costs
Total Orientation Costs = $', verification$turnover$literature_cost * verification$turnover$employees_turning_over, ' + $', verification$turnover$orientation_hours * verification$absenteeism$weighted_avg_hourly_wage * verification$turnover$employees_turning_over, ' + $', 160 * verification$turnover$hr_specialist_wage, '
**Total Orientation Costs = $', format(verification$turnover$t1_orientation, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$t1_orientation, big.mark = ","), '

### T2-T3: Formal Training and On-the-Job Training
Following similar calculations for formal training and OJT costs.

**Total Training Costs**: $', format(verification$turnover$total_training_costs, big.mark = ","), '

## Step 5: Performance Difference

**Formula**: Weighted Average Hourly Wage × 40 hours × 52 weeks × 30% × Number of Employees

**In Plain Language**: New employees typically perform at 70% of the level of experienced employees during their first year. This 30% performance difference represents lost productivity and value.

**The Calculation**:

**Step 1: Define the variables**
- Weighted Average Hourly Wage = $', verification$absenteeism$weighted_avg_hourly_wage, '/hour
- Employees Turning Over = ', verification$turnover$employees_turning_over, '
- Performance Difference Rate = 30% = 0.3

**Step 2: Apply the formula**
Performance Difference = Weighted Average Hourly Wage × 40 hours × 52 weeks × 30% × Employees Turning Over

Performance Difference = $', verification$absenteeism$weighted_avg_hourly_wage, ' × 40 × 52 × 0.3 × ', verification$turnover$employees_turning_over, '

Performance Difference = $', verification$absenteeism$weighted_avg_hourly_wage, ' × ', 40 * 52 * 0.3 * verification$turnover$employees_turning_over, '

**Performance Difference = $', format(verification$turnover$performance_difference, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$performance_difference, big.mark = ","), '

## Step 6: Calculate Total Turnover Costs

**Formula**: Separation Costs + Replacement Costs + Training Costs + Performance Difference

**In Plain Language**: The total cost of turnover is the sum of all costs associated with employees leaving and being replaced: separation costs, replacement costs, training costs, and the performance difference between experienced and new employees.

**The Calculation**:

**Step 1: Sum all cost components**
Total Turnover Costs = Separation Costs + Replacement Costs + Training Costs + Performance Difference

Total Turnover Costs = $', format(verification$turnover$total_separation_costs, big.mark = ","), ' + $', format(verification$turnover$total_replacement_costs, big.mark = ","), ' + $', format(verification$turnover$total_training_costs, big.mark = ","), ' + $', format(verification$turnover$performance_difference, big.mark = ","), '

**Total Turnover Costs = $', format(verification$turnover$total_turnover_cost, big.mark = ","), '**

**Expected Result**: $', format(verification$turnover$total_turnover_cost, big.mark = ","), '

**Cost per Employee**: $', format(verification$turnover$cost_per_employee, big.mark = ","), '

---

# Part C: Human Capital ROI Calculation

## Step 1: Financial Parameters

**Company Financial Data:**
- Total Revenue = $', format(verification$hcroi$total_revenue, big.mark = ","), '
- Total Expenses = $', format(verification$hcroi$total_expenses, big.mark = ","), '
- Payroll & Benefits = $', format(verification$hcroi$payroll_benefits, big.mark = ","), '
- Contingent Costs = $', format(verification$hcroi$contingent_costs, big.mark = ","), '
- Contingent FTEs = ', verification$hcroi$contingent_ftes, '
- Absence Costs = $', format(verification$hcroi$absence_costs, big.mark = ","), '
- Turnover Costs = $', format(verification$hcroi$turnover_costs, big.mark = ","), '

## Step 2: Calculate Human Capital Revenue Factor (HCRF)

**Formula**: Total Revenue ÷ Total Employees

**In Plain Language**: We divide the company total revenue by the number of employees to see how much revenue each employee generates on average. This shows how productive our workforce is at generating income.

**The Calculation**:

**Step 1: Define the variables**
- Total Revenue = $', format(verification$hcroi$total_revenue, big.mark = ","), '
- Total Employees = ', verification$hcroi$total_employees, '

**Step 2: Apply the formula**
HCRF = Total Revenue ÷ Total Employees

HCRF = $', format(verification$hcroi$total_revenue, big.mark = ","), ' ÷ ', verification$hcroi$total_employees, '

**HCRF = $', format(verification$hcroi$hcrf, big.mark = ","), '**

**Expected Result**: $', format(verification$hcroi$hcrf, big.mark = ","), '

## Step 3: Calculate Human Capital Cost Factor (HCCF)

**Formula**: Payroll & Benefits + Contingent Costs + Absence Costs + Turnover Costs

**In Plain Language**: We add up all the costs related to our workforce: what we pay employees and their benefits, what we pay temporary workers, the costs of absenteeism, and the costs of employee turnover. This gives us the total cost of our human capital.

**The Calculation**:

**Step 1: Define the variables**
- Payroll & Benefits = $', format(verification$hcroi$payroll_benefits, big.mark = ","), '
- Contingent Costs = $', format(verification$hcroi$contingent_costs, big.mark = ","), '
- Absence Costs = $', format(verification$hcroi$absence_costs, big.mark = ","), '
- Turnover Costs = $', format(verification$hcroi$turnover_costs, big.mark = ","), '

**Step 2: Apply the formula**
HCCF = Payroll & Benefits + Contingent Costs + Absence Costs + Turnover Costs

HCCF = $', format(verification$hcroi$payroll_benefits, big.mark = ","), ' + $', format(verification$hcroi$contingent_costs, big.mark = ","), ' + $', format(verification$hcroi$absence_costs, big.mark = ","), ' + $', format(verification$hcroi$turnover_costs, big.mark = ","), '

**HCCF = $', format(verification$hcroi$hccf, big.mark = ","), '**

**Expected Result**: $', format(verification$hcroi$hccf, big.mark = ","), '

## Step 4: Calculate Human Capital Value Add (HCVA)

**Formula**: Adjusted Profit for ROI ÷ Total Employees

**In Plain Language**: We take the company profit (after removing human capital costs) and divide it by the number of employees. This shows how much value each employee creates beyond their cost to the company.

**The Calculation**:

**Step 1: Calculate adjusted expenses**
Adjusted Expenses = Total Expenses - Payroll & Benefits - Contingent Costs - Absence Costs - Turnover Costs
Adjusted Expenses = $', format(verification$hcroi$total_expenses, big.mark = ","), ' - $', format(verification$hcroi$payroll_benefits, big.mark = ","), ' - $', format(verification$hcroi$contingent_costs, big.mark = ","), ' - $', format(verification$hcroi$absence_costs, big.mark = ","), ' - $', format(verification$hcroi$turnover_costs, big.mark = ","), '
Adjusted Expenses = $', format(verification$hcroi$total_expenses - verification$hcroi$payroll_benefits - verification$hcroi$contingent_costs - verification$hcroi$absence_costs - verification$hcroi$turnover_costs, big.mark = ","), '

**Step 2: Calculate adjusted profit for ROI**
Adjusted Profit for ROI = Total Revenue - Adjusted Expenses
Adjusted Profit for ROI = $', format(verification$hcroi$total_revenue, big.mark = ","), ' - $', format(verification$hcroi$total_expenses - verification$hcroi$payroll_benefits - verification$hcroi$contingent_costs - verification$hcroi$absence_costs - verification$hcroi$turnover_costs, big.mark = ","), '
**Adjusted Profit for ROI = $', format(verification$hcroi$adjusted_profit_for_roi, big.mark = ","), '**

**Step 3: Calculate HCVA**
HCVA = Adjusted Profit for ROI ÷ Total Employees
HCVA = $', format(verification$hcroi$adjusted_profit_for_roi, big.mark = ","), ' ÷ ', verification$hcroi$total_employees, '
**HCVA = $', format(verification$hcroi$hcva, big.mark = ","), '**

**Expected Results**:
- Adjusted Profit for ROI: $', format(verification$hcroi$adjusted_profit_for_roi, big.mark = ","), '
- HCVA: $', format(verification$hcroi$hcva, big.mark = ","), '

## Step 5: Calculate Human Capital Return on Investment (HCROI)

**Formula**: Adjusted Profit for ROI ÷ HCCF

**In Plain Language**: We divide the company profit (after removing human capital costs) by the total cost of our human capital. This tells us how much profit we get back for every dollar we spend on our workforce.

**The Calculation**:

**Step 1: Apply the formula**
HCROI = Adjusted Profit for ROI ÷ HCCF

**Step 2: Plug in the values**
HCROI = $', format(verification$hcroi$adjusted_profit_for_roi, big.mark = ","), ' ÷ $', format(verification$hcroi$hccf, big.mark = ","), '

**HCROI = $', verification$hcroi$hcroi, ' per dollar invested**

**Expected Result**: $', verification$hcroi$hcroi, ' per dollar invested

## Step 6: Calculate HCROI Dollar per Employee

**Formula**: Adjusted Profit for ROI ÷ Total FTEs (Employees + Contingent Workers)

**In Plain Language**: We divide the company profit (after removing human capital costs) by the total number of full-time equivalent workers (including both regular employees and temporary workers). This shows how much value each worker creates for the company.

**The Calculation**:

**Step 1: Calculate total FTEs**
Total FTEs = Total Employees + Contingent FTEs
Total FTEs = ', verification$hcroi$total_employees, ' + ', verification$hcroi$contingent_ftes, '
**Total FTEs = ', verification$hcroi$total_ftes, '**

**Step 2: Calculate HCROI dollar per employee**
HCROI Dollar per Employee = Adjusted Profit for ROI ÷ Total FTEs
HCROI Dollar per Employee = $', format(verification$hcroi$adjusted_profit_for_roi, big.mark = ","), ' ÷ ', verification$hcroi$total_ftes, '
**HCROI Dollar per Employee = $', format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), '**

**Expected Results**:
- Total FTEs: ', verification$hcroi$total_ftes, '
- HCROI Dollar per Employee: $', format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), '

---

# Summary of Results

## Absenteeism Costs
- **Total Hours Lost**: ', format(verification$absenteeism$total_hours_lost, big.mark = ","), ' hours
- **Direct Wage Costs**: $', format(verification$absenteeism$direct_wage_costs, big.mark = ","), '
- **Supervisor Costs**: $', format(verification$absenteeism$supervisor_costs, big.mark = ","), '
- **Substitute Costs**: $', format(verification$absenteeism$substitute_costs, big.mark = ","), '
- **Productivity Loss**: $', format(verification$absenteeism$productivity_loss, big.mark = ","), '
- **Total Absenteeism Costs**: $', format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), '

## Turnover Costs
- **Employees Turning Over**: ', verification$turnover$employees_turning_over, '
- **Separation Costs**: $', format(verification$turnover$total_separation_costs, big.mark = ","), '
- **Replacement Costs**: $', format(verification$turnover$total_replacement_costs, big.mark = ","), '
- **Training Costs**: $', format(verification$turnover$total_training_costs, big.mark = ","), '
- **Performance Difference**: $', format(verification$turnover$performance_difference, big.mark = ","), '
- **Total Turnover Costs**: $', format(verification$turnover$total_turnover_cost, big.mark = ","), '
- **Cost per Employee**: $', format(verification$turnover$cost_per_employee, big.mark = ","), '

## Human Capital ROI
- **HCRF**: $', format(verification$hcroi$hcrf, big.mark = ","), '
- **HCCF**: $', format(verification$hcroi$hccf, big.mark = ","), '
- **HCVA**: $', format(verification$hcroi$hcva, big.mark = ","), '
- **HCROI**: $', verification$hcroi$hcroi, ' per dollar invested
- **HCROI Dollar per Employee**: $', format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), '

---

# Using the HR Analytics Tool

## Step-by-Step Instructions

1. **Open the HR Analytics Tool**
2. **Navigate to the Absenteeism Calculator**
   - Enter the company parameters from this example
   - Verify your calculations match the expected results
3. **Navigate to the Turnover Calculator**
   - Enter the company parameters from this example
   - Verify your calculations match the expected results
4. **Navigate to the HCROI Calculator**
   - Enter the financial parameters from this example
   - Use the integration checkboxes to automatically include absenteeism and turnover costs
   - Verify your HCROI calculation matches the expected result

## Integration Feature

The HCROI calculator includes checkboxes next to absenteeism and turnover cost inputs. When checked, these will automatically populate with the calculated values from the respective calculators, ensuring consistency across all analyses.

---

# Key Insights

1. **Absenteeism Impact**: Even a 3.5% absenteeism rate costs Bayou Energy Services over $', format(verification$absenteeism$total_absenteeism_costs, big.mark = ","), ' annually.

2. **Turnover Impact**: With 18% annual turnover, the company spends over $', format(verification$turnover$total_turnover_cost, big.mark = ","), ' on turnover-related costs.

3. **HCROI Performance**: The company achieves $', verification$hcroi$hcroi, ' per dollar invested, generating $', format(verification$hcroi$hcroi_dollar_per_employee, big.mark = ","), ' in value per employee.

4. **Integration Value**: By combining absenteeism and turnover costs into the HCROI calculation, we get a more complete picture of human capital performance.

---

*This guide demonstrates how to use the HR Analytics Tool to perform comprehensive human capital analysis. The calculations shown here can be replicated using your own company data to gain insights into your organization\'s human capital performance.*
')
  
  # Write the R Markdown file
  writeLines(rmd_content, "bayou_energy_guide.Rmd")
  
  # Render the PDF
  render("bayou_energy_guide.Rmd", output_format = "pdf_document")
  
  # Clean up temporary files
  unlink(temp_logo)
  
  cat("PDF guide created: bayou_energy_guide.pdf\n")
}

# Create the PDF guide
create_bayou_energy_pdf_guide() 