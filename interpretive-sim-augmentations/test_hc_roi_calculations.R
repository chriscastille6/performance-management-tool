# Test script for Human Capital ROI calculations
# Based on the example provided

# Example data from the teaching materials
total_revenue <- 100000000  # $100M
total_expenses <- 80000000  # $80M
payroll_benefits <- 24000000  # $24M
contingent_costs <- 3750000  # $3.75M
total_employees <- 500  # 500 FTEs
contingent_ftes <- 100  # 100 FTEs
absence_costs <- 200000  # $200K
turnover_costs_input <- 3600000  # $3.6M

# Calculate total FTEs
total_ftes <- total_employees + contingent_ftes
cat("Total FTEs:", total_ftes, "\n")

# 1. Human Capital Revenue Factor (HCRF)
hcrf <- total_revenue / total_ftes
cat("HCRF = $", format(hcrf, big.mark = ",", scientific = FALSE), "\n")
cat("Expected: $166,666.67\n")
cat("Match:", abs(hcrf - 166666.67) < 1, "\n\n")

# 2. Human Capital Cost Factor (HCCF)
hccf <- payroll_benefits + contingent_costs + absence_costs + turnover_costs_input
cat("HCCF = $", format(hccf, big.mark = ",", scientific = FALSE), "\n")
cat("Expected: $31,550,000\n")
cat("Match:", abs(hccf - 31550000) < 1, "\n\n")

# 3. Human Capital Value Add (HCVA)
# Adjusted profit measure: Revenue - (Expenses - Pay and Benefits - Contingent Costs - Absenteeism - Turnover)
adjusted_expenses <- total_expenses - payroll_benefits - contingent_costs - absence_costs - turnover_costs_input
adjusted_profit <- total_revenue - adjusted_expenses
hcva <- adjusted_profit / total_ftes
cat("HCVA = $", format(hcva, big.mark = ",", scientific = FALSE), "\n")
cat("Expected: $85,917\n")
cat("Match:", abs(hcva - 85917) < 1, "\n\n")

# 4. Human Capital Return on Investment (HCROI)
# HCROI = (Revenue - (Expenses - Human Capital Cost Factor)) / Human Capital Cost Factor
adjusted_expenses_for_roi <- total_expenses - hccf
adjusted_profit_for_roi <- total_revenue - adjusted_expenses_for_roi
hcroi <- adjusted_profit_for_roi / hccf
cat("HCROI =", format(hcroi, big.mark = ",", scientific = FALSE), "\n")
cat("Expected: 1.63\n")
cat("Match:", abs(hcroi - 1.63) < 0.01, "\n\n")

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
    paste0("$", format(adjusted_profit_for_roi, big.mark = ",", scientific = FALSE), " / $", format(hccf, big.mark = ",", scientific = FALSE))
  ),
  Result = c(
    paste0("$", format(round(hcrf, 2), big.mark = ",", scientific = FALSE)),
    paste0("$", format(round(hccf, 2), big.mark = ",", scientific = FALSE)),
    paste0("$", format(round(hcva, 2), big.mark = ",", scientific = FALSE)),
    paste0(format(round(hcroi, 2), big.mark = ",", scientific = FALSE), " (", format(round(hcroi * 100, 1), big.mark = ",", scientific = FALSE), "%)")
  )
)

print("Detailed Calculations Table:")
print(calculations_table)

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

print("\nCost Breakdown:")
print(analysis_data) 