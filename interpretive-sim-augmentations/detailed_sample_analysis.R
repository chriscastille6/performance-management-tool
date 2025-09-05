# Detailed Sample Reports Analysis
# Examine each Excel file individually and map data to calculator requirements

library(readxl)
library(dplyr)
library(tidyr)

# Function to safely read Excel files and show full structure
analyze_excel_file <- function(file_path, file_name) {
  cat(paste0(rep("\n", 2)))
  cat(paste0(rep("=", 60)), "\n")
  cat("ANALYZING:", file_name, "\n")
  cat(paste0(rep("=", 60)), "\n")
  
  tryCatch({
    sheets <- excel_sheets(file_path)
    cat("Available sheets:", paste(sheets, collapse = ", "), "\n\n")
    
    for (sheet in sheets) {
      cat("SHEET:", sheet, "\n")
      cat(paste0(rep("-", 40)), "\n")
      
      # Read the sheet
      data <- read_excel(file_path, sheet = sheet)
      
      # Show structure
      cat("Dimensions:", dim(data), "\n")
      cat("Column names:\n")
      for (i in 1:ncol(data)) {
        col_name <- names(data)[i]
        col_type <- class(data[[i]])[1]
        cat("  ", i, ":", col_name, "(", col_type, ")\n")
      }
      
      # Show first few rows
      cat("\nFirst 5 rows:\n")
      print(head(data, 5))
      
      # Show summary statistics for numeric columns
      numeric_cols <- sapply(data, is.numeric)
      if (any(numeric_cols)) {
        cat("\nNumeric column summaries:\n")
        for (col in names(data)[numeric_cols]) {
          if (!all(is.na(data[[col]]))) {
            cat("  ", col, ":", round(mean(data[[col]], na.rm = TRUE), 2), 
                "(mean), range:", round(min(data[[col]], na.rm = TRUE), 2), 
                "to", round(max(data[[col]], na.rm = TRUE), 2), "\n")
          }
        }
      }
      
      cat(paste0(rep("\n", 2)))
    }
  }, error = function(e) {
    cat("ERROR reading", file_name, ":", e$message, "\n")
  })
}

# Analyze each file individually
files_to_analyze <- c(
  "staffing.xlsx",
  "wages.xlsx", 
  "compensation.xlsx",
  "benefits.xlsx",
  "budget.xlsx",
  "training.xlsx",
  "dashboard.xlsx",
  "demographics.xlsx"
)

for (file in files_to_analyze) {
  file_path <- paste0("data/sample_reports/", file)
  analyze_excel_file(file_path, file)
}

# Now create a mapping summary
cat(paste0(rep("\n", 3)))
cat(paste0(rep("=", 80)), "\n")
cat("DATA MAPPING SUMMARY FOR INTEGRATED CALCULATORS\n")
cat(paste0(rep("=", 80)), "\n")

cat("\n1. TURNOVER COST CALCULATOR MAPPING\n")
cat(paste0(rep("-", 40)), "\n")

cat("✓ DIRECTLY AVAILABLE:\n")
cat("  - Total employees: staffing.xlsx (need to count by job level)\n")
cat("  - Turnover rates: staffing.xlsx (need to calculate from data)\n")
cat("  - Pay rates: wages.xlsx (quarterly wages by job level)\n")
cat("  - Benefits: benefits.xlsx (benefit costs and percentages)\n")

cat("\n⚠ NEEDS ASSUMPTIONS/ESTIMATES:\n")
cat("  - HR specialist wage: Use Level 4 wage as proxy\n")
cat("  - Separation pay weeks: Default to 2 weeks\n")
cat("  - Job availability fees: Default to $500\n")
cat("  - Recruitment costs: Default to $1,000 per hire\n")
cat("  - Training hours: Default to 40 hours\n")
cat("  - Performance difference: Default to $5,000\n")

cat("\n2. ABSENTEEISM COST CALCULATOR MAPPING\n")
cat(paste0(rep("-", 40)), "\n")

cat("✓ DIRECTLY AVAILABLE:\n")
cat("  - Total employees: staffing.xlsx\n")
cat("  - Pay rates: wages.xlsx\n")
cat("  - Benefits: benefits.xlsx\n")

cat("\n⚠ NEEDS ASSUMPTIONS/ESTIMATES:\n")
cat("  - Absenteeism days: Need to find in simulation data\n")
cat("  - Convert days to hours: 8 hours per day\n")
cat("  - Supervisor ratios: Default to 1:20\n")
cat("  - Productivity loss: Default to 15%\n")
cat("  - Substitute wage: Use Level 1 wage as proxy\n")

cat("\n3. HUMAN CAPITAL ROI CALCULATOR MAPPING\n")
cat(paste0(rep("-", 40)), "\n")

cat("✓ DIRECTLY AVAILABLE:\n")
cat("  - Revenue: budget.xlsx\n")
cat("  - Total expenses: budget.xlsx\n")
cat("  - Payroll costs: compensation.xlsx\n")
cat("  - Employee counts: staffing.xlsx\n")

cat("\n⚠ NEEDS ASSUMPTIONS/ESTIMATES:\n")
cat("  - Contingent worker costs: Default to 25% of regular payroll\n")
cat("  - Absence costs: Calculated from absenteeism calculator\n")
cat("  - Turnover costs: Calculated from turnover calculator\n")

cat("\n4. PART-TIME WORKER HANDLING\n")
cat(paste0(rep("-", 40)), "\n")
cat("  - Initially: Set to 0 (not available in early simulation rounds)\n")
cat("  - Later: Allow user input when part-time workers become available\n")
cat("  - Flexible approach: Add part-time worker inputs to all calculators\n")

cat("\n5. ABSENTEEISM DAYS TO HOURS CONVERSION\n")
cat(paste0(rep("-", 40)), "\n")
cat("  - Find absenteeism days in simulation data\n")
cat("  - Convert: days * 8 hours/day = hours lost\n")
cat("  - Use this in absenteeism cost calculations\n")

cat("\n6. DEFAULT VALUES (from our previous work)\n")
cat(paste0(rep("-", 40)), "\n")
cat("  - HR specialist wage: $30/hour\n")
cat("  - Separation pay weeks: 2\n")
cat("  - Job availability fees: $500\n")
cat("  - Training hours: 40\n")
cat("  - Performance difference: $5,000\n")
cat("  - Supervisor ratio: 1:20\n")
cat("  - Productivity loss: 15%\n")
cat("  - Contingent worker costs: 25% of payroll\n")

cat("\n7. IMPLEMENTATION PLAN\n")
cat(paste0(rep("-", 40)), "\n")
cat("1. Build zip file parser\n")
cat("2. Create data extraction functions for each Excel file\n")
cat("3. Map available data to calculator inputs\n")
cat("4. Use default values for missing data (clearly marked)\n")
cat("5. Allow manual override of all values\n")
cat("6. Document all assumptions and data sources\n")
cat("7. Test with current sample_reports\n")

cat("\n8. ASSUMPTIONS TO DOCUMENT\n")
cat(paste0(rep("-", 40)), "\n")
cat("  - HR specialist wage estimated from Level 4 wage\n")
cat("  - Standard industry practices for separation pay, recruitment costs\n")
cat("  - Typical supervisor-to-employee ratios\n")
cat("  - Standard productivity loss percentages\n")
cat("  - Contingent worker costs as percentage of regular payroll\n")
cat("  - 8-hour workday for absenteeism conversion\n") 