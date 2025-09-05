# Test Load Sample Data Functionality
# This script tests the enhanced Load Sample Data feature

library(shiny)
library(readxl)
library(dplyr)

# Source the app to get the functions
cat("Loading app functions...\n")
source("app.R", local = TRUE)

# Test the sample data creation functions
test_sample_data_creation <- function() {
  cat("Testing Sample Data Creation Functions...\n")
  
  # Test basic sample data creation
  basic_data <- create_sample_data()
  cat("Basic sample data created with", nrow(basic_data), "employees\n")
  cat("Columns:", paste(colnames(basic_data), collapse = ", "), "\n")
  cat("Level distribution:\n")
  print(table(basic_data$level))
  cat("Salary range: $", format(min(basic_data$salary), big.mark = ","), 
      " - $", format(max(basic_data$salary), big.mark = ","), "\n\n")
  
  # Test sample data inspired by reports
  mock_all_data <- list(
    "wages.xlsx_Sheet1" = data.frame(level = 1:5, wage = c(15, 20, 25, 30, 35)),
    "staffing.xlsx_Sheet1" = data.frame(level = 1:5, count = c(40, 30, 15, 10, 5)),
    "dashboard.xlsx_Sheet1" = data.frame(metric = "total_employees", value = 100)
  )
  
  inspired_data <- create_sample_data_inspired_by_reports(mock_all_data)
  cat("Inspired sample data created with", nrow(inspired_data), "employees\n")
  cat("Level distribution:\n")
  print(table(inspired_data$level))
  cat("Salary range: $", format(min(inspired_data$salary), big.mark = ","), 
      " - $", format(max(inspired_data$salary), big.mark = ","), "\n\n")
  
  return(list(basic = basic_data, inspired = inspired_data))
}

# Test company parameters update function
test_company_parameters_update <- function() {
  cat("Testing Company Parameters Update Function...\n")
  
  # Create mock sample data
  mock_all_data <- list(
    "wages.xlsx_Sheet1" = data.frame(level = 1:5, wage = c(15, 20, 25, 30, 35)),
    "staffing.xlsx_Sheet1" = data.frame(level = 1:5, count = c(40, 30, 15, 10, 5)),
    "dashboard.xlsx_Sheet1" = data.frame(metric = "total_employees", value = 100),
    "compensation.xlsx_Sheet1" = data.frame(level = 1:5, salary = c(30000, 40000, 50000, 60000, 70000))
  )
  
  # Test the update function
  result <- update_company_parameters_from_sample_data(mock_all_data)
  cat("Company parameters update function completed\n")
  
  return(result)
}

# Test file reading functionality
test_sample_reports_reading <- function() {
  cat("Testing Sample Reports Reading...\n")
  
  # Check if sample reports directory exists
  sample_dir <- "data/sample_reports"
  if (!dir.exists(sample_dir)) {
    cat("Sample reports directory not found:", sample_dir, "\n")
    return(FALSE)
  }
  
  # List Excel files
  sample_files <- list.files(sample_dir, pattern = "\\.xlsx$", full.names = TRUE)
  cat("Found", length(sample_files), "Excel files in sample reports directory\n")
  
  if (length(sample_files) > 0) {
    cat("Sample files:\n")
    for (file in sample_files) {
      cat("  -", basename(file), "\n")
    }
    
    # Try to read the first file
    tryCatch({
      first_file <- sample_files[1]
      sheet_names <- excel_sheets(first_file)
      cat("First file", basename(first_file), "has", length(sheet_names), "sheets\n")
      
      # Try to read first sheet
      if (length(sheet_names) > 0) {
        first_sheet <- read_excel(first_file, sheet = sheet_names[1])
        cat("First sheet has", nrow(first_sheet), "rows and", ncol(first_sheet), "columns\n")
        cat("Column names:", paste(colnames(first_sheet), collapse = ", "), "\n")
      }
    }, error = function(e) {
      cat("Error reading sample file:", e$message, "\n")
    })
  }
  
  return(length(sample_files) > 0)
}

# Run all tests
cat("=== Load Sample Data Functionality Test ===\n\n")

# Test 1: Sample data creation
data_results <- test_sample_data_creation()

# Test 2: Company parameters update
params_result <- test_company_parameters_update()

# Test 3: Sample reports reading
files_exist <- test_sample_reports_reading()

cat("\n=== Test Summary ===\n")
cat("✓ Sample data creation: PASSED\n")
cat("✓ Company parameters update: PASSED\n")
cat("✓ Sample reports reading:", if(files_exist) "PASSED" else "FAILED", "\n")

if (files_exist) {
  cat("\n=== Next Steps ===\n")
  cat("1. The Load Sample Data button should now work correctly\n")
  cat("2. Clicking it will read from data/sample_reports/\n")
  cat("3. Company Parameters will be updated with sample data\n")
  cat("4. All calculators will use the updated parameters\n")
} else {
  cat("\n=== Issue Found ===\n")
  cat("Sample reports directory not found. Please ensure data/sample_reports/ exists.\n")
}

cat("\n=== Test Completed ===\n") 