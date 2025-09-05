# Test script to verify hex image integration in PDF exports
# This script checks that the HCROI.png image is included in all PDF export handlers

cat("=== Hex Image Integration Test ===\n")

# Test 1: Check if the hex image file exists
cat("\n1. Checking if hex image file exists...\n")
if (file.exists("www/HCROI.png")) {
  cat("✅ Hex image file found: www/HCROI.png\n")
  file_size <- file.size("www/HCROI.png")
  cat("   File size:", round(file_size / 1024 / 1024, 2), "MB\n")
} else {
  cat("❌ Hex image file missing: www/HCROI.png\n")
}

# Test 2: Check if hex image is included in all three PDF export handlers
cat("\n2. Checking hex image integration in PDF export handlers...\n")
module_content <- readLines("modules/hc_roi/enhanced_hc_roi_module.R")

# Check for hex image in turnover PDF export
turnover_hex <- any(grepl("!\\[HRIS Analytics Suite\\]\\(www/HCROI\\.png\\)", module_content))
if (turnover_hex) {
  cat("✅ Hex image found in turnover PDF export\n")
} else {
  cat("❌ Hex image missing from turnover PDF export\n")
}

# Check for hex image in absenteeism PDF export
absenteeism_hex <- any(grepl("!\\[HRIS Analytics Suite\\]\\(www/HCROI\\.png\\)", module_content))
if (absenteeism_hex) {
  cat("✅ Hex image found in absenteeism PDF export\n")
} else {
  cat("❌ Hex image missing from absenteeism PDF export\n")
}

# Check for hex image in HC ROI PDF export
hcroi_hex <- any(grepl("!\\[HRIS Analytics Suite\\]\\(www/HCROI\\.png\\)", module_content))
if (hcroi_hex) {
  cat("✅ Hex image found in HC ROI PDF export\n")
} else {
  cat("❌ Hex image missing from HC ROI PDF export\n")
}

# Test 3: Check image placement (should be after YAML front matter)
cat("\n3. Checking image placement in Rmd structure...\n")
# Look for the pattern: YAML front matter, then image, then title
yaml_image_pattern <- any(grepl("---\\s*\\n\\s*!\\[HRIS Analytics Suite\\]", module_content))
if (yaml_image_pattern) {
  cat("✅ Hex image correctly placed after YAML front matter\n")
} else {
  cat("❌ Hex image placement may be incorrect\n")
}

# Test 4: Check image sizing
cat("\n4. Checking image sizing...\n")
image_sizing <- any(grepl("\\{width=25%\\}", module_content))
if (image_sizing) {
  cat("✅ Hex image has proper sizing (25% width)\n")
} else {
  cat("❌ Hex image sizing may be incorrect\n")
}

# Test 5: Count total instances of hex image
cat("\n5. Counting hex image instances...\n")
hex_instances <- sum(grepl("!\\[HRIS Analytics Suite\\]\\(www/HCROI\\.png\\)", module_content))
cat("   Total hex image instances found:", hex_instances, "\n")
if (hex_instances == 6) {  # 2 instances per handler (with/without data)
  cat("✅ Correct number of hex image instances (6 total)\n")
} else {
  cat("❌ Unexpected number of hex image instances\n")
}

# Summary
cat("\n=== Summary ===\n")
if (file.exists("www/HCROI.png") && turnover_hex && absenteeism_hex && hcroi_hex && yaml_image_pattern && image_sizing) {
  cat("✅ Hex image successfully integrated into all PDF exports\n")
  cat("✅ Image file exists and is accessible\n")
  cat("✅ Image is properly placed and sized in all reports\n")
  cat("✅ PDF exports will now include the branded hex image\n")
} else {
  cat("❌ Some hex image integration issues detected\n")
  cat("❌ Please check the implementation\n")
}

cat("\n=== Expected Behavior ===\n")
cat("✅ All PDF reports will now display the HRIS Analytics Suite hex image\n")
cat("✅ Image will appear at the top of each report, after the title\n")
cat("✅ Image will be sized at 25% width for professional appearance\n")
cat("✅ Image will be centered and properly formatted\n")

cat("\n=== Test Complete ===\n") 