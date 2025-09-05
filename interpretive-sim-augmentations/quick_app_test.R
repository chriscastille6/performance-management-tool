# Quick App Test Script
# Provides sample input values for testing the Shiny app

cat("Human Capital Analytics - Quick App Test Values\n")
cat("=", 50, "\n\n")

cat("Use these values to test the app manually:\n\n")

# Test Scenario 1: Normal Operations
cat("SCENARIO 1: Normal Operations\n")
cat("Turnover Calculator:\n")
cat("- Total Employees: 500\n")
cat("- Turnover Rate: 15%\n")
cat("- HR Specialist Wage: $30/hour\n")
cat("- Weighted Average Pay: $25/hour\n")
cat("- Separation Pay Weeks: 2\n")
cat("- Job Availability Fees: $500\n")
cat("- Performance Difference: $5,000\n\n")

cat("Absenteeism Calculator:\n")
cat("- Total Employees: 500\n")
cat("- Hours Lost: 20,000\n")
cat("- Weighted Average Hourly Wage: $25\n")
cat("- Benefits Percentage: 30%\n")
cat("- Supervisor Hours per Week: 5\n")
cat("- Number of Supervisors: 25\n\n")

cat("HC ROI Calculator:\n")
cat("- Total Revenue: $100,000,000\n")
cat("- Total Expenses: $80,000,000\n")
cat("- Payroll and Benefits: $24,000,000\n")
cat("- Contingent Costs: $3,750,000\n")
cat("- Total Employees: 500\n")
cat("- Absence Costs: $200,000\n")
cat("- Turnover Costs: $3,600,000\n\n")

# Test Scenario 2: Functional Turnover
cat("SCENARIO 2: Functional Turnover (Negative Performance Difference)\n")
cat("Turnover Calculator:\n")
cat("- Total Employees: 300\n")
cat("- Turnover Rate: 12%\n")
cat("- HR Specialist Wage: $28/hour\n")
cat("- Weighted Average Pay: $22/hour\n")
cat("- Performance Difference: -$3,000 (NEGATIVE)\n\n")

cat("Absenteeism Calculator:\n")
cat("- Total Employees: 300\n")
cat("- Hours Lost: 12,000\n")
cat("- Weighted Average Hourly Wage: $22\n")
cat("- Benefits Percentage: 28%\n\n")

cat("HC ROI Calculator:\n")
cat("- Total Revenue: $60,000,000\n")
cat("- Total Expenses: $48,000,000\n")
cat("- Payroll and Benefits: $14,400,000\n")
cat("- Contingent Costs: $2,250,000\n")
cat("- Total Employees: 300\n")
cat("- Absence Costs: $120,000\n")
cat("- Turnover Costs: $1,080,000\n\n")

# Test Scenario 3: Edge Cases
cat("SCENARIO 3: Edge Cases\n")
cat("Zero Turnover:\n")
cat("- Total Employees: 100\n")
cat("- Turnover Rate: 0%\n\n")

cat("Zero Absenteeism:\n")
cat("- Total Employees: 100\n")
cat("- Hours Lost: 0\n\n")

cat("High Turnover:\n")
cat("- Total Employees: 1000\n")
cat("- Turnover Rate: 30%\n")
cat("- Performance Difference: $8,000\n\n")

cat("Small Organization:\n")
cat("- Total Employees: 10\n")
cat("- Turnover Rate: 20%\n")
cat("- Hours Lost: 500\n\n")

# Test Scenario 4: Negative ROI
cat("SCENARIO 4: Negative ROI\n")
cat("HC ROI Calculator:\n")
cat("- Total Revenue: $10,000,000\n")
cat("- Total Expenses: $15,000,000 (Higher than revenue)\n")
cat("- Payroll and Benefits: $8,000,000\n")
cat("- Contingent Costs: $2,000,000\n")
cat("- Total Employees: 100\n")
cat("- Absence Costs: $500,000\n")
cat("- Turnover Costs: $2,500,000\n\n")

cat("TESTING INSTRUCTIONS:\n")
cat("1. Launch the app: Rscript -e \"library(shiny); runApp('app.R', port = 3838)\"\n")
cat("2. Navigate to each calculator tab\n")
cat("3. Enter the values above\n")
cat("4. Click 'Calculate' buttons\n")
cat("5. Verify results match expected outputs\n")
cat("6. Check Sankey diagrams display correctly\n")
cat("7. Test PDF export functionality\n\n")

cat("EXPECTED BEHAVIORS:\n")
cat("✓ All calculations should complete without errors\n")
cat("✓ Negative performance difference should show as green branch in Sankey\n")
cat("✓ Zero values should result in zero costs\n")
cat("✓ Negative ROI should display correctly\n")
cat("✓ Sankey diagrams should be responsive and visually clear\n")
cat("✓ PDF exports should generate without errors\n\n")

cat("TROUBLESHOOTING:\n")
cat("- If calculations fail, check input validation\n")
cat("- If Sankey doesn't display, check plotly library\n")
cat("- If PDF export fails, check rmarkdown installation\n")
cat("- If app crashes, check for missing dependencies\n\n")

cat("Test completed successfully if all scenarios work as expected!\n") 