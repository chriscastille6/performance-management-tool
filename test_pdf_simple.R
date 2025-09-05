# Simple PDF generation test
library(rmarkdown)

# Create a simple R Markdown file for testing
test_content <- '---
title: "Simple Test PDF"
author: "Test"
date: "`r Sys.Date()`"
output: 
  pdf_document:
    toc: true
    number_sections: true
---

# Test Document

This is a simple test to check PDF generation.

## Section 1

Some content here.

## Section 2

More content.

```{r}
# Simple R code
x <- 1:10
mean(x)
```
'

# Write the test file
writeLines(test_content, "test_simple.Rmd")

# Try to render it
tryCatch({
  render("test_simple.Rmd", output_format = "pdf_document")
  cat("Simple PDF test successful!\n")
}, error = function(e) {
  cat("Error in simple PDF test:\n")
  cat(e$message, "\n")
})

# Clean up
if(file.exists("test_simple.Rmd")) file.remove("test_simple.Rmd")
if(file.exists("test_simple.pdf")) {
  cat("Test PDF created successfully: test_simple.pdf\n")
  file.remove("test_simple.pdf")
} 