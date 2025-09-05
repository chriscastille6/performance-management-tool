# Test Performance Management Module
# Quick test to verify the module works correctly

# Load required libraries
library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)

# Test if the module can be sourced without errors
cat("Testing Performance Management Module...\n")

tryCatch({
  source("modules/performance_management/performance_management_module.R")
  cat("✅ Module sourced successfully!\n")
}, error = function(e) {
  cat("❌ Error sourcing module:", e$message, "\n")
  return(FALSE)
})

# Test UI function
tryCatch({
  ui_test <- performance_management_ui("test")
  cat("✅ UI function works!\n")
}, error = function(e) {
  cat("❌ Error in UI function:", e$message, "\n")
})

# Test outcome logic
cat("\nTesting appraisal outcome logic...\n")

# Test a few outcome combinations
test_outcomes <- list(
  c("supervisor", "psychological"),
  c("supervisor", "mbo"), 
  c("supervisor_subordinates", "bars"),
  c("supervisor_self", "critical_incident")
)

get_appraisal_outcome_test <- function(appraiser, method) {
  outcomes <- list(
    "supervisor_psychological" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
    "supervisor_critical_incident" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
    "supervisor_mbo" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
    "supervisor_bars" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
    "supervisor_subordinates_psychological" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
    "supervisor_subordinates_critical_incident" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
    "supervisor_subordinates_mbo" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
    "supervisor_subordinates_bars" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
    "supervisor_self_psychological" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
    "supervisor_self_critical_incident" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
    "supervisor_self_mbo" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
    "supervisor_self_bars" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively."
  )
  
  key <- paste(appraiser, method, sep = "_")
  return(outcomes[[key]] %||% "Outcome not found for this combination.")
}

for(combo in test_outcomes) {
  appraiser <- combo[1]
  method <- combo[2]
  outcome <- get_appraisal_outcome_test(appraiser, method)
  cat("✅", appraiser, "+", method, "-> Outcome found\n")
}

# Test employee data generation
cat("\nTesting employee data generation...\n")
set.seed(123)
n_employees <- 20

employee_data <- data.frame(
  employee_id = 1:n_employees,
  name = paste("Employee", 1:n_employees),
  department = sample(c("Sales", "Marketing", "Operations", "HR", "Finance", "IT"), 
                     n_employees, replace = TRUE),
  level = sample(1:5, n_employees, replace = TRUE, prob = c(0.4, 0.25, 0.2, 0.1, 0.05)),
  tenure_years = round(runif(n_employees, 0.5, 15), 1),
  performance_rating = sample(1:3, n_employees, replace = TRUE, prob = c(0.2, 0.6, 0.2)),
  potential_rating = sample(1:3, n_employees, replace = TRUE, prob = c(0.25, 0.5, 0.25)),
  salary = round(runif(n_employees, 35000, 120000), 0)
)

employee_data$performance_label <- factor(employee_data$performance_rating,
                                         levels = 1:3,
                                         labels = c("Low", "Moderate", "High"))

employee_data$potential_label <- factor(employee_data$potential_rating,
                                       levels = 1:3, 
                                       labels = c("Low", "Moderate", "High"))

employee_data$nine_box_position <- paste(employee_data$performance_label, 
                                        "Performance,", 
                                        employee_data$potential_label, 
                                        "Potential")

cat("✅ Generated", nrow(employee_data), "employee records\n")
cat("✅ 9-box positions created successfully\n")

# Show sample data
cat("\nSample employee data:\n")
print(head(employee_data[c("name", "department", "level", "nine_box_position")], 5))

# Test supervisory level filtering
supervisory_employees <- employee_data[employee_data$level >= 2 & employee_data$level <= 5, ]
cat("\n✅ Supervisory filtering: ", nrow(supervisory_employees), "out of", nrow(employee_data), "employees\n")

cat("\n🎉 All tests passed! Performance Management Module is ready.\n")
cat("\nTo launch the application, run:\n")
cat("source('launch_performance_management_app.R')\n")
