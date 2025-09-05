#!/usr/bin/env Rscript

# Demo script to show how synthetic data is generated based on sample reports
cat("=== HR Budget Analysis - Data Generation Demo ===\n\n")

# Load required packages
library(readxl)
library(dplyr)

# Standalone version of create_sample_data function
create_sample_data_demo <- function() {
  # First, try to read sample reports to understand the data structure
  sample_dir <- file.path("..", "sample reports")
  real_data_patterns <- list()
  
  if (dir.exists(sample_dir)) {
    files <- list.files(sample_dir, pattern = "\\.xlsx$", full.names = TRUE)
    
    # Read sample files to understand real data patterns
    for (file in files) {
      tryCatch({
        df <- read_excel(file)
        file_name <- basename(file)
        
        # Store patterns from different file types
        if (grepl("staffing", file_name, ignore.case = TRUE)) {
          real_data_patterns$staffing <- df
        } else if (grepl("compensation|wages", file_name, ignore.case = TRUE)) {
          real_data_patterns$compensation <- df
        } else if (grepl("training", file_name, ignore.case = TRUE)) {
          real_data_patterns$training <- df
        } else if (grepl("budget", file_name, ignore.case = TRUE)) {
          real_data_patterns$budget <- df
        } else if (grepl("benefits", file_name, ignore.case = TRUE)) {
          real_data_patterns$benefits <- df
        } else if (grepl("demographics", file_name, ignore.case = TRUE)) {
          real_data_patterns$demographics <- df
        }
      }, error = function(e) {
        # Skip files that can't be read
        cat("Could not read file:", file, "-", e$message, "\n")
      })
    }
  }
  
  # Extract real patterns from sample reports
  departments <- c("Engineering", "Marketing", "HR", "Finance", "Sales", "Operations", "IT")
  salary_ranges <- list(
    "Engineering" = c(80000, 120000),
    "Marketing" = c(60000, 90000),
    "HR" = c(55000, 85000),
    "Finance" = c(65000, 95000),
    "Sales" = c(50000, 80000),
    "Operations" = c(45000, 75000),
    "IT" = c(70000, 110000)
  )
  
  # If we have real data, use it to inform our synthetic data
  if (length(real_data_patterns) > 0) {
    cat("   Found", length(real_data_patterns), "sample report types to analyze\n")
    
    # Extract department patterns from real data
    for (pattern_name in names(real_data_patterns)) {
      df <- real_data_patterns[[pattern_name]]
      
      # Look for department-like columns
      dept_cols <- grep("department|dept|division|team", colnames(df), ignore.case = TRUE, value = TRUE)
      if (length(dept_cols) > 0) {
        dept_values <- unique(df[[dept_cols[1]]])
        if (length(dept_values) > 0 && !all(is.na(dept_values))) {
          departments <- unique(c(departments, as.character(dept_values)))
        }
      }
      
      # Look for salary-like columns
      salary_cols <- grep("salary|wage|compensation|pay", colnames(df), ignore.case = TRUE, value = TRUE)
      if (length(salary_cols) > 0) {
        salary_values <- df[[salary_cols[1]]]
        salary_values <- salary_values[!is.na(salary_values) & salary_values > 0]
        if (length(salary_values) > 0) {
          # Update salary ranges based on real data
          # Only try to match departments if we have department columns
          if (length(dept_cols) > 0) {
            for (dept in departments) {
              if (dept %in% df[[dept_cols[1]]]) {
                dept_salaries <- salary_values[df[[dept_cols[1]]] == dept]
                if (length(dept_salaries) > 0) {
                  salary_ranges[[dept]] <- c(
                    max(30000, min(dept_salaries, na.rm = TRUE)),
                    max(50000, max(dept_salaries, na.rm = TRUE))
                  )
                }
              }
            }
          }
        }
      }
    }
  }
  
  # Generate synthetic data based on real patterns
  set.seed(123)
  n_employees <- 50
  
  # Create employee IDs
  employee_ids <- paste0("E", sprintf("%03d", 1:n_employees))
  
  # Generate departments with realistic distribution
  dept_probs <- c(0.25, 0.15, 0.10, 0.15, 0.20, 0.10, 0.05)  # Engineering, Marketing, HR, Finance, Sales, Operations, IT
  if (length(dept_probs) < length(departments)) {
    dept_probs <- c(dept_probs, rep(0.05, length(departments) - length(dept_probs)))
  }
  dept_probs <- dept_probs[1:length(departments)]
  dept_probs <- dept_probs / sum(dept_probs)  # Normalize
  
  departments_assigned <- sample(departments, n_employees, replace = TRUE, prob = dept_probs)
  
  # Generate salaries based on department-specific ranges
  salaries <- numeric(n_employees)
  for (i in 1:n_employees) {
    dept <- departments_assigned[i]
    if (dept %in% names(salary_ranges)) {
      range <- salary_ranges[[dept]]
      salaries[i] <- round(runif(1, range[1], range[2]))
    } else {
      salaries[i] <- round(rnorm(1, mean = 75000, sd = 15000))
    }
  }
  
  # Generate training budgets (typically 5-15% of salary)
  training_budgets <- round(salaries * runif(n_employees, 0.05, 0.15))
  
  # Generate admin costs (typically 3-8% of salary)
  admin_costs <- round(salaries * runif(n_employees, 0.03, 0.08))
  
  # Create the synthetic dataset
  sample_data <- data.frame(
    employee_id = employee_ids,
    department = departments_assigned,
    salary = salaries,
    training_budget = training_budgets,
    admin_costs = admin_costs
  )
  
  return(sample_data)
}

cat("1. Checking for sample reports...\n")
sample_dir <- file.path("..", "sample reports")

if (dir.exists(sample_dir)) {
  files <- list.files(sample_dir, pattern = "\\.xlsx$", full.names = TRUE)
  cat("   Found", length(files), "Excel files in sample reports directory\n")
  
  if (length(files) > 0) {
    cat("   Files found:\n")
    for (file in files) {
      cat("   -", basename(file), "\n")
    }
  }
} else {
  cat("   Sample reports directory not found\n")
}

cat("\n2. Generating synthetic data inspired by sample reports...\n")
synthetic_data <- create_sample_data_demo()

cat("   Generated", nrow(synthetic_data), "employee records\n")
cat("   Departments found:", paste(unique(synthetic_data$department), collapse = ", "), "\n")
cat("   Salary range: $", format(min(synthetic_data$salary), big.mark = ","), 
    "to $", format(max(synthetic_data$salary), big.mark = ","), "\n")
cat("   Training budget range: $", format(min(synthetic_data$training_budget), big.mark = ","), 
    "to $", format(max(synthetic_data$training_budget), big.mark = ","), "\n")

cat("\n3. Sample of generated data:\n")
print(head(synthetic_data, 5))

cat("\n4. Department summary:\n")
dept_summary <- synthetic_data %>%
  group_by(department) %>%
  summarise(
    count = n(),
    avg_salary = mean(salary),
    avg_training = mean(training_budget),
    .groups = 'drop'
  )
print(dept_summary)

cat("\n✅ Data generation demo complete!\n")
cat("The synthetic data reflects patterns found in real HR reports while maintaining privacy.\n") 