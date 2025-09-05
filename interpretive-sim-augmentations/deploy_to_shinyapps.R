# Deploy Performance Management Tool to ShinyApps.io
# Run this script to deploy the app to your ShinyApps.io account

# Load required libraries
library(rsconnect)
library(here)

# Set working directory to the app root
setwd(here::here("interpretive-sim-augmentations"))

cat("🚀 Deploying Performance Management Tool to ShinyApps.io\n")
cat("======================================================\n\n")

# Check if rsconnect is configured
accounts <- rsconnect::accounts()
if(nrow(accounts) == 0) {
  cat("❌ No ShinyApps.io account configured.\n")
  cat("📋 Please run the following commands to configure your account:\n")
  cat("   1. rsconnect::setAccountInfo(name='your-account', token='your-token', secret='your-secret')\n")
  cat("   2. Then re-run this script\n\n")
  cat("🔗 Get your token and secret from: https://www.shinyapps.io/admin/#/tokens\n")
  stop("Account configuration required")
}

cat("✅ ShinyApps.io account found:", accounts$name[1], "\n\n")

# Deployment configuration
app_name <- "performance-management-tool"
app_title <- "Performance Management Role-Play Tool"

cat("📦 Deployment Configuration:\n")
cat("   App Name:", app_name, "\n")
cat("   App Title:", app_title, "\n")
cat("   Account:", accounts$name[1], "\n\n")

# Files to include in deployment
files_to_deploy <- c(
  "run_performance_app.R",
  "modules/performance_management/performance_management_module.R",
  "www/HCROI.png"
)

# Check if files exist
missing_files <- files_to_deploy[!file.exists(files_to_deploy)]
if(length(missing_files) > 0) {
  cat("❌ Missing required files:\n")
  for(file in missing_files) {
    cat("   -", file, "\n")
  }
  stop("Please ensure all required files are present")
}

cat("✅ All required files found\n\n")

# Create app.R for ShinyApps.io deployment
app_r_content <- '
# Performance Management Tool - ShinyApps.io Entry Point
# Load required libraries
library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)
library(rmarkdown)

# Source the performance management module
source("modules/performance_management/performance_management_module.R")

# UI
ui <- dashboardPage(
  dashboardHeader(title = "Performance Management Tool"),
  dashboardSidebar(
    sidebarMenu(
      menuItem("Performance Management", tabName = "performance", icon = icon("users"))
    )
  ),
  dashboardBody(
    tabItems(
      tabItem(tabName = "performance", performance_management_ui("performance"))
    )
  )
)

# Server
server <- function(input, output, session) {
  performance_management_server("performance")
}

# Run the app
shinyApp(ui = ui, server = server)
'

writeLines(app_r_content, "app.R")
cat("✅ Created app.R for ShinyApps.io deployment\n\n")

# Deploy to ShinyApps.io
cat("🚀 Starting deployment...\n")

tryCatch({
  rsconnect::deployApp(
    appDir = ".",
    appFiles = c("app.R", files_to_deploy),
    appName = app_name,
    appTitle = app_title,
    account = accounts$name[1],
    forceUpdate = TRUE,
    launch.browser = TRUE
  )
  
  cat("\n🎉 Deployment successful!\n")
  cat("🌐 Your app is available at: https://", accounts$name[1], ".shinyapps.io/", app_name, "\n", sep="")
  cat("📊 Manage your app at: https://www.shinyapps.io/admin/#/dashboard\n")
  
}, error = function(e) {
  cat("\n❌ Deployment failed:", e$message, "\n")
  cat("🔧 Troubleshooting tips:\n")
  cat("   1. Check your internet connection\n")
  cat("   2. Verify your ShinyApps.io account status\n")
  cat("   3. Ensure all required packages are available\n")
  cat("   4. Check the ShinyApps.io logs for detailed error information\n")
})

cat("\n📋 Deployment Summary:\n")
cat("   Local Development: http://localhost:3838\n")
cat("   Production URL: https://", accounts$name[1], ".shinyapps.io/", app_name, "\n", sep="")
cat("   Source Code: https://github.com/ccastille/Web-apps-for-HRIS\n")
cat("   Version: 1.0 (", format(Sys.Date(), "%B %Y"), ")\n")
