# Common Utility Functions
# This file contains functions used across multiple modules

library(dplyr)
library(plotly)
library(DT)

# Format currency values
format_currency <- function(value, decimals = 0) {
  paste0("$", format(round(value, decimals), big.mark = ","))
}

# Format percentage values
format_percentage <- function(value, decimals = 1) {
  paste0(round(value, decimals), "%")
}

# Calculate correlation between two vectors
calculate_correlation <- function(x, y) {
  if (length(x) != length(y)) {
    stop("Vectors must have the same length")
  }
  cor(x, y, use = "complete.obs")
}

# Generate color palette
get_color_palette <- function(n) {
  colors <- c('#2E86AB', '#A23B72', '#F18F01', '#C73E1D', '#4ECDC4', 
              '#45B7D1', '#96CEB4', '#FFE66D', '#FF6B6B', '#6C5B7B')
  if (n <= length(colors)) {
    return(colors[1:n])
  } else {
    # Generate additional colors if needed
    additional_colors <- rainbow(n - length(colors))
    return(c(colors, additional_colors))
  }
}

# Create a standardized plot theme
standard_plot_theme <- function() {
  list(
    font = list(family = "Arial, sans-serif", size = 12),
    plot_bgcolor = "white",
    paper_bgcolor = "white",
    margin = list(t = 50, r = 50, b = 50, l = 50)
  )
}

# Calculate ROI
calculate_roi <- function(return_amount, investment_amount) {
  if (investment_amount == 0) return(0)
  ((return_amount - investment_amount) / investment_amount) * 100
}

# Calculate compound annual growth rate
calculate_cagr <- function(initial_value, final_value, periods) {
  if (initial_value <= 0 || periods <= 0) return(0)
  ((final_value / initial_value) ^ (1 / periods) - 1) * 100
}

# Generate sample data for testing
generate_sample_data <- function(n_employees = 100) {
  set.seed(123)  # For reproducible results
  
  departments <- c("Production", "Sales", "Marketing", "HR", "Finance", "IT", "Operations")
  levels <- c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")
  
  data.frame(
    employee_id = paste0("EMP", str_pad(1:n_employees, 3, pad = "0")),
    department = sample(departments, n_employees, replace = TRUE, prob = c(0.3, 0.2, 0.1, 0.05, 0.05, 0.1, 0.2)),
    level = sample(levels, n_employees, replace = TRUE, prob = c(0.4, 0.3, 0.15, 0.1, 0.04, 0.01)),
    salary = rnorm(n_employees, 50000, 15000),
    performance_rating = rnorm(n_employees, 3.5, 0.8),
    training_budget = rnorm(n_employees, 2000, 500),
    hire_date = sample(seq(as.Date("2018-01-01"), as.Date("2023-12-31"), by = "day"), n_employees),
    status = "Active"
  )
}

# Validate numeric input
validate_numeric_input <- function(value, min_val = NULL, max_val = NULL) {
  if (is.null(value) || is.na(value)) return(FALSE)
  if (!is.numeric(value)) return(FALSE)
  if (!is.null(min_val) && value < min_val) return(FALSE)
  if (!is.null(max_val) && value > max_val) return(FALSE)
  return(TRUE)
}

# Create summary statistics
create_summary_stats <- function(data, numeric_cols) {
  summary_list <- list()
  
  for (col in numeric_cols) {
    if (col %in% names(data)) {
      summary_list[[col]] <- list(
        mean = mean(data[[col]], na.rm = TRUE),
        median = median(data[[col]], na.rm = TRUE),
        min = min(data[[col]], na.rm = TRUE),
        max = max(data[[col]], na.rm = TRUE),
        sd = sd(data[[col]], na.rm = TRUE)
      )
    }
  }
  
  return(summary_list)
}

# Export data to various formats
export_data <- function(data, filename, format = "csv") {
  if (format == "csv") {
    write.csv(data, file = filename, row.names = FALSE)
  } else if (format == "excel") {
    library(writexl)
    write_xlsx(data, path = filename)
  } else if (format == "json") {
    library(jsonlite)
    write_json(data, path = filename)
  }
}

# Create a standardized datatable
create_datatable <- function(data, page_length = 10, scroll_x = TRUE) {
  datatable(data,
            options = list(
              pageLength = page_length,
              scrollX = scroll_x,
              dom = 'Bfrtip',
              buttons = c('copy', 'csv', 'excel')
            ),
            extensions = 'Buttons')
}

# Calculate workforce metrics
calculate_workforce_metrics <- function(data) {
  metrics <- list()
  
  if ("department" %in% names(data)) {
    metrics$dept_distribution <- data %>%
      group_by(department) %>%
      summarise(count = n()) %>%
      arrange(desc(count))
  }
  
  if ("level" %in% names(data)) {
    metrics$level_distribution <- data %>%
      group_by(level) %>%
      summarise(count = n()) %>%
      arrange(factor(level, levels = c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")))
  }
  
  if ("salary" %in% names(data)) {
    metrics$salary_stats <- list(
      mean = mean(data$salary, na.rm = TRUE),
      median = median(data$salary, na.rm = TRUE),
      min = min(data$salary, na.rm = TRUE),
      max = max(data$salary, na.rm = TRUE)
    )
  }
  
  return(metrics)
}

# Log function calls for debugging
log_function_call <- function(function_name, parameters = NULL) {
  timestamp <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  log_entry <- paste(timestamp, "Function:", function_name)
  
  if (!is.null(parameters)) {
    param_str <- paste(names(parameters), parameters, sep = "=", collapse = ", ")
    log_entry <- paste(log_entry, "Parameters:", param_str)
  }
  
  # Write to log file (optional)
  # write(log_entry, file = "app_log.txt", append = TRUE)
  
  # Print to console for debugging
  cat(log_entry, "\n")
} 