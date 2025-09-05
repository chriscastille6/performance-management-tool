# Minimal PDF generation test
cat("Starting PDF generation test...\n")

# Check if required packages are available
tryCatch({
  library(rmarkdown)
  cat("✓ rmarkdown package loaded\n")
}, error = function(e) {
  cat("✗ Error loading rmarkdown:", e$message, "\n")
  stop("rmarkdown package not available")
})

tryCatch({
  library(knitr)
  cat("✓ knitr package loaded\n")
}, error = function(e) {
  cat("✗ Error loading knitr:", e$message, "\n")
  stop("knitr package not available")
})

# Create a very simple R Markdown file
simple_content <- '---
title: "Test PDF"
output: pdf_document
---

# Test

This is a test.

```{r}
cat("Hello from R!")
```
'

# Write the test file
writeLines(simple_content, "simple_test.Rmd")
cat("✓ Created simple_test.Rmd\n")

# Try to render it
tryCatch({
  render("simple_test.Rmd")
  cat("✓ PDF generated successfully!\n")
  
  # Check if file exists
  if(file.exists("simple_test.pdf")) {
    file_size <- file.size("simple_test.pdf")
    cat("✓ PDF file created: simple_test.pdf (", file_size, " bytes)\n")
  } else {
    cat("✗ PDF file not found after generation\n")
  }
  
}, error = function(e) {
  cat("✗ Error generating PDF:", e$message, "\n")
  cat("Error details:", toString(e), "\n")
})

# Clean up
if(file.exists("simple_test.Rmd")) file.remove("simple_test.Rmd")
if(file.exists("simple_test.pdf")) file.remove("simple_test.pdf")

cat("Test completed.\n") 