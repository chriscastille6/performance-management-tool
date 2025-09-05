# Human Capital ROI Implementation

## Overview

The Human Capital ROI module has been completely redesigned to implement the four key Human Capital metrics used in practice, as described in the teaching materials. This provides a comprehensive framework for measuring workforce effectiveness and ROI.

## Four Key Metrics

### 1. Human Capital Revenue Factor (HCRF)
- **Formula:** Revenue / Total FTEs
- **Purpose:** Measures revenue generation per full-time equivalent
- **Example:** $100M revenue / 600 FTEs = $166,666.67 per FTE

### 2. Human Capital Cost Factor (HCCF)
- **Formula:** Pay & Benefits + Contingent Costs + Absence Costs + Turnover Costs
- **Purpose:** Comprehensive measure of workforce costs including indirect costs
- **Example:** $24M + $3.75M + $200K + $3.6M = $31,550,000

### 3. Human Capital Value Add (HCVA)
- **Formula:** (Revenue - Adjusted Expenses) / Total FTEs
- **Purpose:** Measures profitability per FTE (adjusted for human capital costs)
- **Example:** ($100M - $48.45M) / 600 FTEs = $85,917 per FTE

### 4. Human Capital Return on Investment (HCROI)
- **Formula:** (Revenue - Adjusted Expenses) / Human Capital Cost Factor
- **Purpose:** Profitability expressed as return on human capital investment
- **Example:** $51.55M / $31.55M = 1.63 (163% ROI)

## Input Parameters

### Financial Parameters
- **Total Revenue:** Overall organizational revenue
- **Total Expenses:** Total organizational expenses
- **Payroll and Benefits:** Direct compensation costs
- **Contingent Costs:** Costs for part-time/contingent workers

### Workforce Parameters
- **Total Employees (FTEs):** Full-time equivalent employees
- **Contingent Workers (FTEs):** Full-time equivalent contingent workers
- **Absence Costs:** Total absenteeism-related costs
- **Turnover Costs:** Total turnover-related costs

## Features

### Interactive Interface
- **Calculate Button:** Students must enter data and press calculate to see results
- **Conditional Display:** All results are hidden until calculation is performed
- **Professional Layout:** Clean, organized interface suitable for simulation use

### Results Display
- **Value Boxes:** Four main metrics displayed prominently
- **Detailed Calculations Table:** Step-by-step breakdown of each calculation
- **Cost Breakdown Chart:** Pie chart showing HCCF component distribution

### Educational Features
- **Mathematical Transparency:** All formulas and calculations are clearly displayed
- **Real-World Alignment:** Based on actual HR metrics used in practice
- **Simulation Ready:** Generic interface without example-specific branding

## Verification

The implementation has been tested against the provided example and produces exact matches:

| Metric | Calculated | Expected | Match |
|--------|------------|----------|-------|
| HCRF | $166,666.7 | $166,666.67 | ✅ |
| HCCF | $31,550,000 | $31,550,000 | ✅ |
| HCVA | $85,916.67 | $85,917 | ✅ |
| HCROI | 1.63 | 1.63 | ✅ |

## Integration

The Human Capital ROI module is fully integrated with:
- **Turnover Cost Calculator:** Provides turnover costs for HCCF calculation
- **Absenteeism Cost Calculator:** Provides absence costs for HCCF calculation
- **Main App:** Seamlessly integrated into the overall HRIS simulation

## Usage Instructions

1. **Navigate to Human Capital ROI Tab**
2. **Enter Financial Parameters:**
   - Total Revenue
   - Total Expenses
   - Payroll and Benefits
   - Contingent Costs
3. **Enter Workforce Parameters:**
   - Total Employees (FTEs)
   - Contingent Workers (FTEs)
   - Absence Costs (from Absenteeism Calculator)
   - Turnover Costs (from Turnover Calculator)
4. **Click "Calculate Human Capital ROI"**
5. **Review Results:**
   - Four main metrics in value boxes
   - Detailed calculations table
   - Cost breakdown visualization

## Benefits for Students

- **Real-World Application:** Uses actual HR metrics from practice
- **Comprehensive Understanding:** Covers all aspects of human capital measurement
- **Interactive Learning:** Students must understand and input data correctly
- **Visual Feedback:** Clear results and breakdowns for better comprehension
- **Simulation Integration:** Seamlessly works with other HRIS simulation components

## Technical Implementation

- **Modular Design:** Clean separation of UI and server logic
- **Reactive Programming:** Efficient updates based on user input
- **Error Handling:** Graceful handling of missing or invalid data
- **Performance Optimized:** Fast calculations and responsive interface
- **Extensible:** Easy to add additional metrics or modify calculations 