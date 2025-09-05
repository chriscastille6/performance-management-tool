library(shiny)
library(DT)

# Example data (replace with extraction logic in real app)
workforce_size <- 655
weeks_per_quarter <- 13
hours_per_week <- 40
days_per_week <- 5
absenteeism_days <- 498
level_pay <- data.frame(
  Level = paste("Level", 1:5),
  Quarterly = c(15.38 * hours_per_week * weeks_per_quarter, 10000, 12000, 14000, 18000),
  Hourly = c(15.38, 10000 / (hours_per_week * weeks_per_quarter), 12000 / (hours_per_week * weeks_per_quarter), 14000 / (hours_per_week * weeks_per_quarter), 18000 / (hours_per_week * weeks_per_quarter))
)
part_time_employees <- 0
hr_specialist_quarterly <- level_pay$Quarterly[3] # Level 3
hr_specialist_hourly <- level_pay$Hourly[3]
severance_pay <- 0
productivity_loss_dollars <- 5000

total_workdays <- workforce_size * weeks_per_quarter * days_per_week
absenteeism_hours <- absenteeism_days * 8
absenteeism_pct <- round(100 * absenteeism_days / total_workdays, 2)
level2_supervisors <- 49
supervisor_ratio <- paste0("1:", round(workforce_size / level2_supervisors))

# UI
ui <- fluidPage(
  titlePanel("Assumptions & Overrides Table (Sample UI)"),
  DTOutput("assumptions_table"),
  tags$hr(),
  tags$h4("Assumptions Summary"),
  verbatimTextOutput("assumptions_text")
)

# Server
server <- function(input, output, session) {
  # Reactive values for overrides
  rv <- reactiveValues(
    level1_hourly = level_pay$Hourly[1],
    level1_quarterly = level_pay$Quarterly[1],
    level2_hourly = level_pay$Hourly[2],
    level2_quarterly = level_pay$Quarterly[2],
    level3_hourly = level_pay$Hourly[3],
    level3_quarterly = level_pay$Quarterly[3],
    level4_hourly = level_pay$Hourly[4],
    level4_quarterly = level_pay$Quarterly[4],
    level5_hourly = level_pay$Hourly[5],
    level5_quarterly = level_pay$Quarterly[5],
    part_time = part_time_employees,
    hr_specialist_quarterly = hr_specialist_quarterly,
    hr_specialist_hourly = hr_specialist_hourly,
    severance_pay = severance_pay,
    absenteeism_days = absenteeism_days,
    absenteeism_hours = absenteeism_hours,
    productivity_loss_dollars = productivity_loss_dollars
  )
  
  # Data for table
  get_table <- reactive({
    data.frame(
      Variable = c(
        "Level 1 Wage (Quarterly)", "Level 1 Wage (Hourly)",
        "Level 2 Wage (Quarterly)", "Level 2 Wage (Hourly)",
        "Level 3 Wage (Quarterly)", "Level 3 Wage (Hourly)",
        "Level 4 Wage (Quarterly)", "Level 4 Wage (Hourly)",
        "Level 5 Wage (Quarterly)", "Level 5 Wage (Hourly)",
        "Part-Time Employees",
        "HR Specialist Wage (Quarterly)", "HR Specialist Wage (Hourly)",
        "Severance Pay (weeks)",
        "Absenteeism Days", "Absenteeism Hours",
        "Productivity Loss ($)"
      ),
      Value = c(
        rv$level1_quarterly, rv$level1_hourly,
        rv$level2_quarterly, rv$level2_hourly,
        rv$level3_quarterly, rv$level3_hourly,
        rv$level4_quarterly, rv$level4_hourly,
        rv$level5_quarterly, rv$level5_hourly,
        rv$part_time,
        rv$hr_specialist_quarterly, rv$hr_specialist_hourly,
        rv$severance_pay,
        rv$absenteeism_days, rv$absenteeism_hours,
        rv$productivity_loss_dollars
      ),
      Source = c(
        rep("wages.xlsx", 10),
        "staffing.xlsx",
        "Level 3 wage", "Level 3 wage",
        "Default",
        "dashboard.xlsx", "Calculated",
        "User/Default"
      ),
      Notes = c(
        "Hourly × (13×40×5)", "Direct from file",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "Direct from file", "Quarterly / (13×40)",
        "From Part-Time column",
        "Uses Level 3 wage", "Quarterly / (13×40)",
        "Editable",
        "From dashboard", "Days × 8",
        "User-editable $"
      ),
      stringsAsFactors = FALSE
    )
  })
  
  # Render editable table
  output$assumptions_table <- renderDT({
    dat <- get_table()
    dat$Value <- as.character(dat$Value)
    datatable(
      dat,
      editable = list(target = "cell", disable = list(columns = c(0,2,3))),
      rownames = FALSE,
      options = list(dom = 't', paging = FALSE, ordering = FALSE)
    ) %>%
      formatStyle(
        "Source",
        target = "row",
        backgroundColor = styleEqual(
          c("Default", "User/Default", "Calculated"),
          c("#fff3cd", "#d1ecf1", "#cce5ff")
        )
      )
  }, server = FALSE)
  
  # Update values on edit
  observeEvent(input$assumptions_table_cell_edit, {
    info <- input$assumptions_table_cell_edit
    i <- info$row
    value <- as.numeric(info$value)
    varnames <- c(
      "level1_quarterly", "level1_hourly",
      "level2_quarterly", "level2_hourly",
      "level3_quarterly", "level3_hourly",
      "level4_quarterly", "level4_hourly",
      "level5_quarterly", "level5_hourly",
      "part_time",
      "hr_specialist_quarterly", "hr_specialist_hourly",
      "severance_pay",
      "absenteeism_days", "absenteeism_hours",
      "productivity_loss_dollars"
    )
    if (!is.na(value)) {
      rv[[varnames[i]]] <- value
      # Keep HR specialist wage in sync
      if (i == 12) rv$hr_specialist_quarterly <- value * hours_per_week * weeks_per_quarter
      if (i == 11) rv$hr_specialist_hourly <- value / (hours_per_week * weeks_per_quarter)
    }
  })
  
  # Assumptions summary
  output$assumptions_text <- renderPrint({
    cat("• All pay is shown in both quarterly and hourly terms. HR Specialist uses Level 3 wage.\n")
    cat("• Productivity loss is a dollar value, not a percentage.\n")
    cat("• Absenteeism days are converted to hours (days × 8).\n")
    cat("• Part-time employees are detected from the staffing file.\n")
    cat("• Severance pay defaults to $0 but is user-editable.\n")
    cat("• All values are user-editable and sources are shown.\n")
  })
}

shinyApp(ui, server) 