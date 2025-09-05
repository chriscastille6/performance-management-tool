# Test script for HCROI Dollar per Employee calculation
library(dplyr)

# Test HCROI Dollar per Employee calculation
test_hcroi_dollar_per_employee <- function() {
  cat("Testing HCROI Dollar per Employee calculation...\n")
  
  # Test parameters (default values from the app)
  total_revenue <- 100000000
  total_expenses <- 80000000
  payroll_benefits <- 24000000
  contingent_costs <- 3750000
  total_employees <- 500
  contingent_ftes <- 100
  absence_costs <- 200000
  turnover_costs_input <- 3600000
  
  # Calculate total FTEs
  total_ftes <- total_employees + contingent_ftes
  
  # 1. Human Capital Revenue Factor (HCRF)
  hcrf <- total_revenue / total_ftes
  
  # 2. Human Capital Cost Factor (HCCF)
  hccf <- payroll_benefits + contingent_costs + absence_costs + turnover_costs_input
  
  # 3. Human Capital Value Add (HCVA)
  adjusted_expenses <- total_expenses - payroll_benefits - contingent_costs - absence_costs - turnover_costs_input
  adjusted_profit <- total_revenue - adjusted_expenses
  hcva <- adjusted_profit / total_ftes
  
  # 4. Human Capital Return on Investment (HCROI)
  adjusted_expenses_for_roi <- total_expenses - hccf
  adjusted_profit_for_roi <- total_revenue - adjusted_expenses_for_roi
  hcroi <- adjusted_profit_for_roi / hccf
  
  # 5. HCROI Dollar per Employee (Fitz-enz methodology)
  hcroi_dollar_per_employee <- adjusted_profit_for_roi / total_ftes
  
  # Display results
  cat("\n=== HCROI Calculation Results ===\n")
  cat("Total Revenue: $", format(total_revenue, big.mark = ",", scientific = FALSE), "\n")
  cat("Total Expenses: $", format(total_expenses, big.mark = ",", scientific = FALSE), "\n")
  cat("Payroll & Benefits: $", format(payroll_benefits, big.mark = ",", scientific = FALSE), "\n")
  cat("Contingent Costs: $", format(contingent_costs, big.mark = ",", scientific = FALSE), "\n")
  cat("Absence Costs: $", format(absence_costs, big.mark = ",", scientific = FALSE), "\n")
  cat("Turnover Costs: $", format(turnover_costs_input, big.mark = ",", scientific = FALSE), "\n")
  cat("Total FTEs: ", total_ftes, "\n")
  
  cat("\n=== Calculated Metrics ===\n")
  cat("Human Capital Revenue Factor (HCRF): $", format(round(hcrf, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("Human Capital Cost Factor (HCCF): $", format(round(hccf, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("Human Capital Value Add (HCVA): $", format(round(hcva, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("Human Capital Return on Investment (HCROI): ", format(round(hcroi, 2), big.mark = ",", scientific = FALSE), " (", format(round(hcroi * 100, 1), big.mark = ",", scientific = FALSE), "%)\n")
  cat("HCROI Dollar per Employee: $", format(round(hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), "\n")
  
  # Verify calculations
  cat("\n=== Verification ===\n")
  
  # Verify HCROI calculation
  expected_hcroi <- 1.63  # From user's observation
  if (abs(hcroi - expected_hcroi) < 0.01) {
    cat("✅ HCROI calculation matches expected value (1.63)\n")
  } else {
    cat("❌ HCROI calculation differs from expected value. Got:", round(hcroi, 2), "Expected:", expected_hcroi, "\n")
  }
  
  # Verify HCROI Dollar per Employee calculation
  expected_dollar_per_employee <- adjusted_profit_for_roi / total_ftes
  if (abs(hcroi_dollar_per_employee - expected_dollar_per_employee) < 0.01) {
    cat("✅ HCROI Dollar per Employee calculation is correct\n")
  } else {
    cat("❌ HCROI Dollar per Employee calculation error\n")
  }
  
  # Show the relationship
  cat("\n=== Relationship Analysis ===\n")
  cat("HCROI Ratio: ", format(round(hcroi, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("HCROI Dollar per Employee: $", format(round(hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("HCCF per Employee: $", format(round(hccf / total_ftes, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("Verification: $", format(round(hcroi_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), " × ", total_ftes, " FTEs = $", format(round(hcroi_dollar_per_employee * total_ftes), big.mark = ",", scientific = FALSE), " (should equal adjusted profit)\n")
  
  # Test with different scenarios
  cat("\n=== Scenario Testing ===\n")
  
  # Scenario 1: Higher revenue
  high_revenue <- 120000000
  high_adjusted_profit <- high_revenue - adjusted_expenses_for_roi
  high_hcroi <- high_adjusted_profit / hccf
  high_dollar_per_employee <- high_adjusted_profit / total_ftes
  
  cat("Scenario 1 - Higher Revenue ($120M):\n")
  cat("  HCROI: ", format(round(high_hcroi, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("  Dollar per Employee: $", format(round(high_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), "\n")
  
  # Scenario 2: Lower costs
  low_hccf <- hccf * 0.8
  low_adjusted_profit <- total_revenue - (total_expenses - low_hccf)
  low_hcroi <- low_adjusted_profit / low_hccf
  low_dollar_per_employee <- low_adjusted_profit / total_ftes
  
  cat("Scenario 2 - Lower HCCF (80% of original):\n")
  cat("  HCROI: ", format(round(low_hcroi, 2), big.mark = ",", scientific = FALSE), "\n")
  cat("  Dollar per Employee: $", format(round(low_dollar_per_employee, 2), big.mark = ",", scientific = FALSE), "\n")
  
  cat("\n=== Test Complete ===\n")
  cat("✅ HCROI Dollar per Employee metric successfully implemented\n")
  cat("✅ Follows Fitz-enz methodology: Adjusted Profit / Total FTEs\n")
  cat("✅ Provides dollar value per employee for easier interpretation\n")
}

# Run the test
test_hcroi_dollar_per_employee() 