# Analyze Sample Reports
# Extract data from HRManagement simulation output files

library(readxl)
library(dplyr)
library(tidyr)

# Function to safely read Excel files
safe_read_excel <- function(file_path) {
  tryCatch({
    sheets <- excel_sheets(file_path)
    data_list <- list()
    
    for (sheet in sheets) {
      data_list[[sheet]] <- read_excel(file_path, sheet = sheet)
    }
    
    return(data_list)
  }, error = function(e) {
    cat("Error reading", file_path, ":", e$message, "\n")
    return(NULL)
  })
}

# Analyze key files for our integrated system
cat("Analyzing Sample Reports for Integrated Human Capital Analytics\n")
cat("=", 60, "\n\n")

# 1. Staffing data (for employee counts, turnover)
cat("1. STAFFING DATA ANALYSIS\n")
cat("------------------------------\n")
staffing_data <- safe_read_excel("data/sample_reports/staffing.xlsx")
if (!is.null(staffing_data)) {
  cat("Available sheets:", names(staffing_data), "\n")
  for (sheet_name in names(staffing_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(staffing_data[[sheet_name]], 3))
    cat("Dimensions:", dim(staffing_data[[sheet_name]]), "\n")
  }
}

# 2. Compensation data (for pay rates, benefits)
cat("\n2. COMPENSATION DATA ANALYSIS\n")
cat("------------------------------\n")
compensation_data <- safe_read_excel("data/sample_reports/compensation.xlsx")
if (!is.null(compensation_data)) {
  cat("Available sheets:", names(compensation_data), "\n")
  for (sheet_name in names(compensation_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(compensation_data[[sheet_name]], 3))
    cat("Dimensions:", dim(compensation_data[[sheet_name]]), "\n")
  }
}

# 3. Benefits data (for benefits percentages)
cat("\n3. BENEFITS DATA ANALYSIS\n")
cat("------------------------------\n")
benefits_data <- safe_read_excel("data/sample_reports/benefits.xlsx")
if (!is.null(benefits_data)) {
  cat("Available sheets:", names(benefits_data), "\n")
  for (sheet_name in names(benefits_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(benefits_data[[sheet_name]], 3))
    cat("Dimensions:", dim(benefits_data[[sheet_name]]), "\n")
  }
}

# 4. Training data (for training costs)
cat("\n4. TRAINING DATA ANALYSIS\n")
cat("------------------------------\n")
training_data <- safe_read_excel("data/sample_reports/training.xlsx")
if (!is.null(training_data)) {
  cat("Available sheets:", names(training_data), "\n")
  for (sheet_name in names(training_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(training_data[[sheet_name]], 3))
    cat("Dimensions:", dim(training_data[[sheet_name]]), "\n")
  }
}

# 5. Budget data (for financial information)
cat("\n5. BUDGET DATA ANALYSIS\n")
cat("------------------------------\n")
budget_data <- safe_read_excel("data/sample_reports/budget.xlsx")
if (!is.null(budget_data)) {
  cat("Available sheets:", names(budget_data), "\n")
  for (sheet_name in names(budget_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(budget_data[[sheet_name]], 3))
    cat("Dimensions:", dim(budget_data[[sheet_name]]), "\n")
  }
}

# 6. Dashboard data (for overview metrics)
cat("\n6. DASHBOARD DATA ANALYSIS\n")
cat("------------------------------\n")
dashboard_data <- safe_read_excel("data/sample_reports/dashboard.xlsx")
if (!is.null(dashboard_data)) {
  cat("Available sheets:", names(dashboard_data), "\n")
  for (sheet_name in names(dashboard_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(dashboard_data[[sheet_name]], 3))
    cat("Dimensions:", dim(dashboard_data[[sheet_name]]), "\n")
  }
}

# 7. Demographics data (for employee characteristics)
cat("\n7. DEMOGRAPHICS DATA ANALYSIS\n")
cat("------------------------------\n")
demographics_data <- safe_read_excel("data/sample_reports/demographics.xlsx")
if (!is.null(demographics_data)) {
  cat("Available sheets:", names(demographics_data), "\n")
  for (sheet_name in names(demographics_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(demographics_data[[sheet_name]], 3))
    cat("Dimensions:", dim(demographics_data[[sheet_name]]), "\n")
  }
}

# 8. Wages data (for pay rates)
cat("\n8. WAGES DATA ANALYSIS\n")
cat("------------------------------\n")
wages_data <- safe_read_excel("data/sample_reports/wages.xlsx")
if (!is.null(wages_data)) {
  cat("Available sheets:", names(wages_data), "\n")
  for (sheet_name in names(wages_data)) {
    cat("\nSheet:", sheet_name, "\n")
    print(head(wages_data[[sheet_name]], 3))
    cat("Dimensions:", dim(wages_data[[sheet_name]]), "\n")
  }
}

# Summary of data availability
cat("\n\n")
cat("SUMMARY: DATA AVAILABILITY FOR INTEGRATED SYSTEM\n")
cat("==================================================\n")

cat("\nTURNOVER COST CALCULATOR NEEDS:\n")
cat("✓ Employee counts (from staffing.xlsx)\n")
cat("✓ Turnover rates (from staffing.xlsx)\n")
cat("✓ Pay rates (from wages.xlsx, compensation.xlsx)\n")
cat("✓ Benefits percentages (from benefits.xlsx)\n")
cat("? HR specialist wages (may need to estimate)\n")
cat("? Separation pay policies (may need to estimate)\n")
cat("? Recruitment costs (may need to estimate)\n")
cat("? Training costs per hire (from training.xlsx)\n")

cat("\nABSENTEEISM COST CALCULATOR NEEDS:\n")
cat("✓ Employee counts (from staffing.xlsx)\n")
cat("✓ Pay rates (from wages.xlsx)\n")
cat("✓ Benefits percentages (from benefits.xlsx)\n")
cat("? Absenteeism hours (may need to calculate from other data)\n")
cat("? Supervisor ratios (may need to estimate)\n")
cat("? Productivity loss percentages (may need to estimate)\n")

cat("\nHUMAN CAPITAL ROI CALCULATOR NEEDS:\n")
cat("✓ Revenue data (from budget.xlsx)\n")
cat("✓ Total expenses (from budget.xlsx)\n")
cat("✓ Payroll costs (from compensation.xlsx)\n")
cat("✓ Employee counts (from staffing.xlsx)\n")
cat("? Contingent worker costs (may need to estimate)\n")
cat("? Absence costs (calculated from absenteeism calculator)\n")
cat("? Turnover costs (calculated from turnover calculator)\n")

cat("\nMISSING OR UNCLEAR DATA:\n")
cat("- Specific HR specialist wage rates\n")
cat("- Detailed separation pay policies\n")
cat("- Recruitment and hiring costs\n")
cat("- Absenteeism hours data\n")
cat("- Supervisor-to-employee ratios\n")
cat("- Contingent worker costs\n")
cat("- Productivity loss percentages\n")

cat("\nRECOMMENDATIONS:\n")
cat("1. Use available data to populate calculators where possible\n")
cat("2. Create reasonable estimates for missing data based on industry standards\n")
cat("3. Allow manual override of estimated values\n")
cat("4. Document assumptions and data sources\n")
cat("5. Provide clear guidance on data interpretation\n") 