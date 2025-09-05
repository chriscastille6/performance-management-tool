# Test script to verify user_name error is fixed
# This script tests that the enhanced_hc_roi_module no longer has user_name issues

cat("=== Testing user_name fix ===\n")

# Test 1: Check if the module can be sourced without errors
cat("\n1. Testing module sourcing...\n")
tryCatch({
  source("modules/hc_roi/enhanced_hc_roi_module.R")
  cat("✅ Module sourced successfully\n")
}, error = function(e) {
  cat("❌ Error sourcing module:", e$message, "\n")
})

# Test 2: Check function signatures
cat("\n2. Testing function signatures...\n")

# Check UI function
if (exists("enhanced_hc_roi_ui")) {
  ui_args <- formals(enhanced_hc_roi_ui)
  if (length(ui_args) == 1 && names(ui_args)[1] == "id") {
    cat("✅ UI function signature is correct (only 'id' parameter)\n")
  } else {
    cat("❌ UI function has incorrect parameters:", names(ui_args), "\n")
  }
} else {
  cat("❌ UI function not found\n")
}

# Check server function
if (exists("enhanced_hc_roi_server")) {
  server_args <- formals(enhanced_hc_roi_server)
  if (length(server_args) == 1 && names(server_args)[1] == "id") {
    cat("✅ Server function signature is correct (only 'id' parameter)\n")
  } else {
    cat("❌ Server function has incorrect parameters:", names(server_args), "\n")
  }
} else {
  cat("❌ Server function not found\n")
}

# Test 3: Check for any remaining user_name references
cat("\n3. Checking for remaining user_name references...\n")
module_content <- readLines("modules/hc_roi/enhanced_hc_roi_module.R")
user_name_lines <- grep("user_name", module_content)
if (length(user_name_lines) == 0) {
  cat("✅ No user_name references found in module\n")
} else {
  cat("❌ Found user_name references on lines:", user_name_lines, "\n")
  for (line in user_name_lines) {
    cat("   Line", line, ":", module_content[line], "\n")
  }
}

cat("\n=== Test Complete ===\n") 