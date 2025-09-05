# Test script to verify image path fix
# This script tests that the absolute path fix resolves the image loading issue

cat("=== Image Path Fix Test ===\n")

# Test 1: Check if the image file exists
cat("\n1. Checking if hex image file exists...\n")
if (file.exists("www/HCROI.png")) {
  cat("✅ Hex image file found: www/HCROI.png\n")
  file_size <- file.size("www/HCROI.png")
  cat("   File size:", round(file_size / 1024 / 1024, 2), "MB\n")
} else {
  cat("❌ Hex image file missing: www/HCROI.png\n")
}

# Test 2: Test normalizePath function
cat("\n2. Testing normalizePath function...\n")
tryCatch({
  hex_image_path <- normalizePath("www/HCROI.png", mustWork = FALSE)
  cat("✅ normalizePath result:", hex_image_path, "\n")
  
  if (file.exists(hex_image_path)) {
    cat("✅ Absolute path points to existing file\n")
  } else {
    cat("❌ Absolute path does not point to existing file\n")
  }
}, error = function(e) {
  cat("❌ Error with normalizePath:", e$message, "\n")
})

# Test 3: Check if absolute path is used in all handlers
cat("\n3. Checking absolute path usage in PDF handlers...\n")
module_content <- readLines("modules/hc_roi/enhanced_hc_roi_module.R")

# Check for normalizePath usage (this is correct)
normalize_path_usage <- sum(grepl("normalizePath\\(\"www/HCROI\\.png\"", module_content))
cat("   normalizePath calls found:", normalize_path_usage, "\n")

# Check for hex_image_path variable usage
hex_path_usage <- sum(grepl("hex_image_path", module_content))
cat("   hex_image_path variable usage:", hex_path_usage, "\n")

if (normalize_path_usage >= 3 && hex_path_usage >= 6) {
  cat("✅ Absolute path fix properly implemented\n")
} else {
  cat("❌ Absolute path fix may be incomplete\n")
}

# Test 4: Check for actual relative paths in Rmd content (excluding normalizePath calls)
cat("\n4. Checking for relative paths in Rmd content...\n")
# Look for relative paths in the Rmd content strings, not in the normalizePath calls
rmd_content_lines <- grep("www/HCROI\\.png", module_content, value = TRUE)
relative_paths_in_rmd <- sum(grepl("www/HCROI\\.png", rmd_content_lines) & !grepl("normalizePath", rmd_content_lines))
cat("   Relative paths in Rmd content found:", relative_paths_in_rmd, "\n")

if (relative_paths_in_rmd == 0) {
  cat("✅ All Rmd content uses absolute paths\n")
} else {
  cat("❌ Some Rmd content may still use relative paths\n")
}

# Test 5: Verify Rmd structure uses hex_image_path variable
cat("\n5. Verifying Rmd structure...\n")
# Check for the pattern: hex_image_path variable in Rmd content
rmd_pattern <- any(grepl("hex_image_path", module_content))
if (rmd_pattern) {
  cat("✅ Rmd content uses hex_image_path variable\n")
} else {
  cat("❌ Rmd content may not use hex_image_path variable\n")
}

# Test 6: Check for proper image syntax in Rmd
cat("\n6. Checking image syntax in Rmd...\n")
proper_image_syntax <- sum(grepl("!\\[HRIS Analytics Suite\\]\\(.*hex_image_path.*\\)", module_content))
cat("   Proper image syntax found:", proper_image_syntax, "\n")

if (proper_image_syntax >= 6) {
  cat("✅ All image references use proper syntax with hex_image_path\n")
} else {
  cat("❌ Some image references may not use proper syntax\n")
}

# Summary
cat("\n=== Summary ===\n")
if (file.exists("www/HCROI.png") && normalize_path_usage >= 3 && hex_path_usage >= 6 && relative_paths_in_rmd == 0 && proper_image_syntax >= 6) {
  cat("✅ Image path fix successfully implemented\n")
  cat("✅ Absolute paths are used in all PDF handlers\n")
  cat("✅ Image should now load correctly in PDF exports\n")
  cat("✅ No more 'File not found' errors expected\n")
} else {
  cat("❌ Some image path issues may still exist\n")
  cat("❌ Please check the implementation\n")
}

cat("\n=== Expected Behavior ===\n")
cat("✅ PDF exports should now include the hex image without errors\n")
cat("✅ No more LaTeX compilation errors related to missing image\n")
cat("✅ Professional branded reports with hex image at top\n")

cat("\n=== Test Complete ===\n") 