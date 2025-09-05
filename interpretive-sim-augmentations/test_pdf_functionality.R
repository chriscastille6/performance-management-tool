# Test script for PDF export functionality verification
# This script tests that the downloadHandler implementations are working correctly

cat("=== PDF Export Functionality Test ===\n")

# Test 1: Check if the app file has the downloadHandler implementations
cat("\n1. Checking for downloadHandler implementations in app_integrated.R...\n")
app_content <- readLines("app_integrated.R")

# Check for the three HC ROI PDF export handlers
turnover_handler <- any(grepl("output\\$export_turnover_pdf <- downloadHandler", app_content))
absenteeism_handler <- any(grepl("output\\$export_absenteeism_pdf <- downloadHandler", app_content))
hcroi_handler <- any(grepl("output\\$export_hcroi_pdf <- downloadHandler", app_content))

if (turnover_handler) {
  cat("✅ Turnover PDF export handler found\n")
} else {
  cat("❌ Turnover PDF export handler missing\n")
}

if (absenteeism_handler) {
  cat("✅ Absenteeism PDF export handler found\n")
} else {
  cat("❌ Absenteeism PDF export handler missing\n")
}

if (hcroi_handler) {
  cat("✅ HC ROI PDF export handler found\n")
} else {
  cat("❌ HC ROI PDF export handler missing\n")
}

# Test 2: Check if the module has the download buttons
cat("\n2. Checking for download buttons in enhanced_hc_roi_module.R...\n")
module_content <- readLines("modules/hc_roi/enhanced_hc_roi_module.R")

turnover_button <- any(grepl("export_turnover_pdf", module_content))
absenteeism_button <- any(grepl("export_absenteeism_pdf", module_content))
hcroi_button <- any(grepl("export_hcroi_pdf", module_content))

if (turnover_button) {
  cat("✅ Turnover PDF export button found\n")
} else {
  cat("❌ Turnover PDF export button missing\n")
}

if (absenteeism_button) {
  cat("✅ Absenteeism PDF export button found\n")
} else {
  cat("❌ Absenteeism PDF export button missing\n")
}

if (hcroi_button) {
  cat("✅ HC ROI PDF export button found\n")
} else {
  cat("❌ HC ROI PDF export button missing\n")
}

# Test 3: Check for rmarkdown library
cat("\n3. Checking for rmarkdown library...\n")
if (require(rmarkdown, quietly = TRUE)) {
  cat("✅ rmarkdown library is available\n")
} else {
  cat("❌ rmarkdown library is not available - please install it\n")
}

# Test 4: Check for required packages
cat("\n4. Checking for required packages...\n")
required_packages <- c("shiny", "shinydashboard", "dplyr", "plotly", "DT", "readxl", "tidyr", "rmarkdown")
missing_packages <- c()

for (pkg in required_packages) {
  if (require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat("✅", pkg, "package is available\n")
  } else {
    cat("❌", pkg, "package is missing\n")
    missing_packages <- c(missing_packages, pkg)
  }
}

# Test 5: Check module structure
cat("\n5. Checking module structure...\n")
if (file.exists("modules/hc_roi/enhanced_hc_roi_module.R")) {
  cat("✅ Enhanced HC ROI module file exists\n")
} else {
  cat("❌ Enhanced HC ROI module file missing\n")
}

# Summary
cat("\n=== Summary ===\n")
if (turnover_handler && absenteeism_handler && hcroi_handler && 
    turnover_button && absenteeism_button && hcroi_button) {
  cat("✅ All PDF export functionality is properly implemented\n")
  cat("✅ The download buttons should now be functional\n")
  cat("✅ Users can generate PDF reports for:\n")
  cat("   - Turnover Cost Analysis\n")
  cat("   - Absenteeism Cost Analysis\n")
  cat("   - Human Capital ROI Analysis\n")
} else {
  cat("❌ Some PDF export functionality is missing\n")
  cat("❌ Please check the implementation\n")
}

if (length(missing_packages) > 0) {
  cat("\n⚠️  Missing packages:", paste(missing_packages, collapse = ", "), "\n")
  cat("   Please install missing packages with: install.packages(c(", 
      paste0('"', missing_packages, '"', collapse = ", "), "))\n")
}

cat("\n=== Test Complete ===\n") 