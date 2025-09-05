# HRIS Simulator Module
# This module provides a realistic HRIS experience with dynamic data generation

library(dplyr)
library(plotly)
library(DT)
library(stringr)

# UI Component for HRIS Simulator Module
hris_simulator_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    fluidRow(
      box(
        title = "Organization Parameters",
        numericInput(ns("total_employees"), "Total Employees", value = 100, min = 10, max = 1000),
        numericInput(ns("turnover_rate"), "Annual Turnover Rate (%)", value = 15, min = 0, max = 50, step = 0.1),
        numericInput(ns("absenteeism_rate"), "Absenteeism Rate (%)", value = 3, min = 0, max = 20, step = 0.1),
        numericInput(ns("avg_salary"), "Average Salary", value = 50000, min = 20000, max = 200000),
        selectInput(ns("company_performance"), "Company Performance", 
                   choices = c("Excellent", "Good", "Average", "Poor", "Critical")),
        actionButton(ns("generate_data"), "Generate Employee Data", class = "btn-primary"),
        width = 6
      ),
      box(
        title = "Data Export Options",
        checkboxInput(ns("include_names"), "Include Employee Names", value = TRUE),
        checkboxInput(ns("include_demographics"), "Include Demographics", value = TRUE),
        checkboxInput(ns("include_performance"), "Include Performance Data", value = TRUE),
        checkboxInput(ns("include_turnover_reasons"), "Include Turnover Reasons", value = TRUE),
        downloadButton(ns("download_csv"), "Download CSV"),
        downloadButton(ns("download_excel"), "Download Excel"),
        width = 6
      )
    ),
    fluidRow(
      tabBox(
        title = "HRIS Dashboard",
        id = ns("hris_tabs"),
        width = 12,
        tabPanel("Employee Overview", 
                 fluidRow(
                   valueBoxOutput(ns("total_emp_count"), width = 3),
                   valueBoxOutput(ns("active_emp_count"), width = 3),
                   valueBoxOutput(ns("new_hires_count"), width = 3),
                   valueBoxOutput(ns("separations_count"), width = 3)
                 ),
                 fluidRow(
                   box(
                     title = "Employee Distribution by Department",
                     plotlyOutput(ns("dept_distribution")),
                     width = 6
                   ),
                   box(
                     title = "Employee Distribution by Level",
                     plotlyOutput(ns("level_distribution")),
                     width = 6
                   )
                 )
        ),
        tabPanel("Turnover Analysis",
                 fluidRow(
                   box(
                     title = "Turnover Trends",
                     plotlyOutput(ns("turnover_trend")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Turnover Reasons",
                     plotlyOutput(ns("turnover_reasons")),
                     width = 6
                   ),
                   box(
                     title = "Turnover by Department",
                     plotlyOutput(ns("turnover_by_dept")),
                     width = 6
                   )
                 )
        ),
        tabPanel("Performance Metrics",
                 fluidRow(
                   box(
                     title = "Performance Distribution",
                     plotlyOutput(ns("performance_dist")),
                     width = 6
                   ),
                   box(
                     title = "Performance by Department",
                     plotlyOutput(ns("performance_by_dept")),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Performance Table",
                     DTOutput(ns("performance_table")),
                     width = 12
                   )
                 )
        ),
        tabPanel("Demographics",
                 fluidRow(
                   box(
                     title = "Demographics Overview",
                     verbatimTextOutput(ns("demographics_summary")),
                     width = 12
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Age Distribution",
                     plotlyOutput(ns("age_distribution")),
                     width = 6
                   ),
                   box(
                     title = "Gender Distribution",
                     plotlyOutput(ns("gender_distribution")),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Department by Gender",
                     plotlyOutput(ns("dept_gender_distribution")),
                     width = 6
                   ),
                   box(
                     title = "Level by Gender",
                     plotlyOutput(ns("level_gender_distribution")),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Salary Distribution by Gender",
                     plotlyOutput(ns("salary_gender_box")),
                     width = 6
                   ),
                   box(
                     title = "Performance by Gender",
                     plotlyOutput(ns("performance_gender_box")),
                     width = 6
                   )
                 ),
                 fluidRow(
                   box(
                     title = "Demographics Table",
                     DTOutput(ns("demographics_table")),
                     width = 12
                   )
                 )
        ),
        tabPanel("Employee Details",
                 fluidRow(
                   box(
                     title = "Employee Database",
                     DTOutput(ns("employee_table")),
                     width = 12
                   )
                 )
        )
      )
    )
  )
}

# Server Component for HRIS Simulator Module
hris_simulator_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values
    employee_data <- reactiveVal(NULL)
    turnover_data <- reactiveVal(NULL)
    
    # Generate sample names
    generate_names <- function(n) {
      first_names <- c("James", "Mary", "John", "Patricia", "Robert", "Jennifer", "Michael", "Linda", 
                      "William", "Elizabeth", "David", "Barbara", "Richard", "Susan", "Joseph", "Jessica",
                      "Thomas", "Sarah", "Christopher", "Karen", "Charles", "Nancy", "Daniel", "Lisa",
                      "Matthew", "Betty", "Anthony", "Helen", "Mark", "Sandra", "Donald", "Donna",
                      "Steven", "Carol", "Paul", "Ruth", "Andrew", "Sharon", "Joshua", "Michelle",
                      "Kenneth", "Laura", "Kevin", "Emily", "Brian", "Kimberly", "George", "Deborah",
                      "Edward", "Dorothy", "Ronald", "Lisa", "Timothy", "Nancy", "Jason", "Karen",
                      "Jeffrey", "Betty", "Ryan", "Helen", "Jacob", "Sandra", "Gary", "Donna",
                      "Nicholas", "Carol", "Eric", "Ruth", "Jonathan", "Sharon", "Stephen", "Michelle",
                      "Larry", "Laura", "Justin", "Emily", "Scott", "Kimberly", "Brandon", "Deborah",
                      "Benjamin", "Dorothy", "Samuel", "Lisa", "Frank", "Nancy", "Gregory", "Karen",
                      "Raymond", "Betty", "Alexander", "Helen", "Patrick", "Sandra", "Jack", "Donna",
                      "Dennis", "Carol", "Jerry", "Ruth", "Tyler", "Sharon", "Aaron", "Michelle",
                      "Jose", "Laura", "Adam", "Emily", "Nathan", "Kimberly", "Henry", "Deborah",
                      "Douglas", "Dorothy", "Zachary", "Lisa", "Peter", "Nancy", "Kyle", "Karen",
                      "Walter", "Betty", "Ethan", "Helen", "Jeremy", "Sandra", "Harold", "Donna",
                      "Carl", "Carol", "Keith", "Ruth", "Roger", "Sharon", "Gerald", "Michelle",
                      "Christian", "Laura", "Terry", "Emily", "Sean", "Kimberly", "Gavin", "Deborah",
                      "Jeffery", "Dorothy", "Bruce", "Lisa", "Alan", "Nancy", "Harry", "Karen",
                      "Dwayne", "Betty", "Louis", "Helen", "Wayne", "Sandra", "Roy", "Donna",
                      "Eugene", "Carol", "Jordan", "Ruth", "Bryan", "Sharon", "Billy", "Michelle",
                      "Joe", "Laura", "Lawrence", "Emily", "Seth", "Kimberly", "Evan", "Deborah",
                      "Darren", "Dorothy", "Randy", "Lisa", "Vincent", "Nancy", "Victor", "Karen",
                      "Russell", "Betty", "Micheal", "Helen", "Bobby", "Sandra", "Johnny", "Donna",
                      "Phillip", "Carol", "Douglas", "Ruth")
      
      last_names <- c("Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis",
                     "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Wilson", "Anderson",
                     "Thomas", "Taylor", "Moore", "Jackson", "Martin", "Lee", "Perez", "Thompson",
                     "White", "Harris", "Sanchez", "Clark", "Ramirez", "Lewis", "Robinson", "Walker",
                     "Young", "Allen", "King", "Wright", "Scott", "Torres", "Nguyen", "Hill", "Flores",
                     "Green", "Adams", "Nelson", "Baker", "Hall", "Rivera", "Campbell", "Mitchell",
                     "Carter", "Roberts", "Gomez", "Phillips", "Evans", "Turner", "Diaz", "Parker",
                     "Cruz", "Edwards", "Collins", "Reyes", "Stewart", "Morris", "Morales", "Murphy",
                     "Cook", "Rogers", "Gutierrez", "Ortiz", "Morgan", "Cooper", "Peterson", "Bailey",
                     "Reed", "Kelly", "Howard", "Ramos", "Kim", "Cox", "Ward", "Richardson", "Watson",
                     "Brooks", "Chavez", "Wood", "James", "Bennett", "Gray", "Mendoza", "Ruiz", "Hughes",
                     "Price", "Alvarez", "Castillo", "Sanders", "Patel", "Myers", "Long", "Ross",
                     "Foster", "Jimenez", "Powell", "Jenkins", "Perry", "Russell", "Sullivan", "Bell",
                     "Coleman", "Butler", "Henderson", "Barnes", "Gonzales", "Fisher", "Vasquez",
                     "Simmons", "Romero", "Jordan", "Patterson", "Alexander", "Hamilton", "Graham",
                     "Reynolds", "Griffin", "Wallace", "Moreno", "West", "Cole", "Hayes", "Chavez",
                     "Gibson", "Bryant", "Ellis", "Stevens", "Murray", "Ford", "Marshall", "Owens",
                     "Mcdonald", "Harrison", "Ruiz", "Kennedy", "Wells", "Alvarez", "Woods", "Mendoza",
                     "Chen", "Oliver", "Richardson", "Schmidt", "Stanley", "Black", "Meyer", "Lowe",
                     "Carlson", "Hoffman", "Hart", "Cunningham", "Bradley", "Hunt", "Kennedy", "Marshall",
                     "Dixon", "Crawford", "Webb", "Holmes", "Freeman", "Gordon", "Palmer", "Burns",
                     "Henry", "Spencer", "Gardner", "Stephens", "Payne", "Pierce", "Berry", "Matthews",
                     "Arnold", "Wagner", "Willis", "Ray", "Watkins", "Olson", "Carroll", "Duncan",
                     "Snyder", "Hart", "Cunningham", "Bradley", "Lane", "Andrews", "Ruiz", "Harper",
                     "Fox", "Riley", "Armstrong", "Carpenter", "Weaver", "Greene", "Lawrence", "Elliott",
                     "Chavez", "Sims", "Austin", "Peters", "Kelley", "Franklin", "Lawson", "Fields",
                     "Gutierrez", "Ryan", "Schmidt", "Carr", "Vasquez", "Castillo", "Wheeler", "Chapman",
                     "Oliver", "Montgomery", "Richards", "Williamson", "Johnston", "Banks", "Meyer",
                     "Bishop", "Mccoy", "Howell", "Alvarez", "Morrison", "Hansen", "Fernandez", "Garza",
                     "Harvey", "Little", "Burton", "Stanley", "Nguyen", "George", "Jacobs", "Reid",
                     "Kim", "Fuller", "Lynch", "Dean", "Gilbert", "Garrett", "Romero", "Welch", "Larson",
                     "Frazier", "Burke", "Hanson", "Day", "Mendoza", "Moreno", "Bowman", "Medina",
                     "Fowler", "Brewer", "Hoffman", "Carlson", "Silva", "Pearson", "Holland", "Douglas",
                     "Fleming", "Jensen", "Vargas", "Byrd", "Davidson", "Hopkins", "May", "Terry",
                     "Herrera", "Wade", "Soto", "Walters", "Curtis", "Neal", "Caldwell", "Lowe", "Jennings",
                     "Barnett", "Graves", "Jimenez", "Horton", "Shelton", "Barrett", "Obrien", "Castro",
                     "Sutton", "Gregory", "Mckinney", "Lucas", "Miles", "Craig", "Rodriquez", "Chambers",
                     "Holt", "Lambert", "Fletcher", "Watts", "Bates", "Hale", "Rhodes", "Pena", "Beck",
                     "Newman", "Haynes", "Mcdaniel", "Mendez", "Bush", "Vaughn", "Parks", "Dawson",
                     "Santiago", "Norris", "Hardy", "Love", "Steele", "Curry", "Powers", "Schultz",
                     "Barker", "Guzman", "Page", "Munoz", "Ball", "Keller", "Chandler", "Weber",
                     "Leonard", "Walsh", "Lyons", "Ramsey", "Wolfe", "Schneider", "Mullins", "Benson",
                     "Sharp", "Bowen", "Daniel", "Barber", "Cummings", "Hines", "Baldwin", "Griffith",
                     "Valdez", "Hubbard", "Salazar", "Reeves", "Warner", "Stevenson", "Burgess", "Santos",
                     "Tate", "Cross", "Garner", "Mann", "Mack", "Moss", "Thornton", "Dennis", "Mcgee",
                     "Farmer", "Delgado", "Aguilar", "Vega", "Glover", "Manning", "Cohen", "Harmon",
                     "Rodgers", "Robbins", "Newton", "Todd", "Blair", "Higgins", "Ingram", "Reese",
                     "Cannon", "Strickland", "Townsend", "Potter", "Goodwin", "Walton", "Rowe", "Hampton",
                     "Ortega", "Patton", "Swanson", "Joseph", "Francis", "Goodman", "Maldonado", "Yates",
                     "Becker", "Erickson", "Hodges", "Rios", "Conner", "Adkins", "Webster", "Norman",
                     "Malone", "Hammond", "Flowers", "Cobb", "Moody", "Quinn", "Blake", "Maxwell",
                     "Pope", "Floyd", "Osborne", "Paul", "Mccarthy", "Guerrero", "Lindsey", "Estrada",
                     "Sandoval", "Gibbs", "Tyler", "Gross", "Fitzgerald", "Stokes", "Doyle", "Sherman",
                     "Saunders", "Wise", "Colon", "Gill", "Alvarado", "Greer", "Padilla", "Simon",
                     "Waters", "Nunez", "Ballard", "Schwartz", "Mcbride", "Houston", "Christensen",
                     "Klein", "Pratt", "Briggs", "Parsons", "Mclaughlin", "Zimmerman", "French", "Buchanan",
                     "Moran", "Copeland", "Roy", "Pittman", "Brady", "Mccormick", "Holloway", "Brock",
                     "Poole", "Frank", "Logan", "Owen", "Bass", "Marsh", "Drake", "Wong", "Jefferson",
                     "Park", "Morton", "Abbott", "Sparks", "Patrick", "Norton", "Huff", "Clayton",
                     "Massey", "Lloyd", "Figueroa", "Carson", "Bowers", "Roberson", "Barton", "Tran",
                     "Lamb", "Harrington", "Casey", "Boone", "Cortez", "Clarke", "Mathis", "Singleton",
                     "Wilkins", "Cain", "Bryan", "Underwood", "Hogan", "Mckenzie", "Collier", "Luna",
                     "Phelps", "Mcguire", "Allison", "Bridges", "Wilkerson", "Nash", "Summers", "Atkins")
      
      sample(first_names, n, replace = TRUE)
    }
    
    # Generate employee data
    observeEvent(input$generate_data, {
      total_emp <- input$total_employees
      turnover_rate <- input$turnover_rate / 100
      absenteeism_rate <- input$absenteeism_rate / 100
      avg_salary <- input$avg_salary
      performance <- input$company_performance
      
      # Generate departments and levels
      departments <- c("Production", "Sales", "Marketing", "HR", "Finance", "IT", "Operations", "Customer Service")
      levels <- c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")
      
      # Performance impact on turnover reasons
      performance_impact <- switch(performance,
        "Excellent" = list(voluntary = 0.3, performance = 0.1, restructuring = 0.1, other = 0.5),
        "Good" = list(voluntary = 0.4, performance = 0.15, restructuring = 0.1, other = 0.35),
        "Average" = list(voluntary = 0.5, performance = 0.2, restructuring = 0.15, other = 0.15),
        "Poor" = list(voluntary = 0.6, performance = 0.25, restructuring = 0.1, other = 0.05),
        "Critical" = list(voluntary = 0.7, performance = 0.3, restructuring = 0.05, other = 0.05)
      )
      
      # Generate employee data with demographics
      emp_data <- data.frame(
        employee_id = paste0("EMP", str_pad(1:total_emp, 3, pad = "0")),
        first_name = generate_names(total_emp),
        last_name = sample(last_names, total_emp, replace = TRUE),
        department = sample(departments, total_emp, replace = TRUE, prob = c(0.3, 0.2, 0.1, 0.05, 0.05, 0.1, 0.15, 0.05)),
        level = sample(levels, total_emp, replace = TRUE, prob = c(0.4, 0.3, 0.15, 0.1, 0.04, 0.01)),
        hire_date = sample(seq(as.Date("2018-01-01"), as.Date("2023-12-31"), by = "day"), total_emp),
        salary = rnorm(total_emp, avg_salary, avg_salary * 0.2),
        performance_rating = rnorm(total_emp, 3.5, 0.8),
        absenteeism_days = rpois(total_emp, absenteeism_rate * 250),
        status = "Active",
        # Add demographics
        gender = sample(c("Male", "Female", "Non-binary"), total_emp, replace = TRUE, prob = c(0.45, 0.45, 0.1)),
        age = round(rnorm(total_emp, 35, 10)), # Age with mean 35, SD 10
        education = sample(c("High School", "Associate's", "Bachelor's", "Master's", "PhD"), 
                          total_emp, replace = TRUE, prob = c(0.2, 0.15, 0.4, 0.2, 0.05)),
        ethnicity = sample(c("White", "Black", "Hispanic", "Asian", "Other"), 
                          total_emp, replace = TRUE, prob = c(0.6, 0.12, 0.18, 0.08, 0.02))
      )
      
      # Adjust salary by level
      level_multipliers <- c(Entry = 0.7, Intermediate = 1.0, Senior = 1.3, Manager = 1.6, Director = 2.0, Executive = 3.0)
      emp_data$salary <- emp_data$salary * level_multipliers[emp_data$level]
      
      # Generate turnover data
      turnover_count <- round(total_emp * turnover_rate)
      turnover_employees <- sample(1:total_emp, turnover_count)
      
      turnover_data_list <- list()
      for (i in turnover_employees) {
        reason_type <- sample(c("voluntary", "performance", "restructuring", "other"), 1, 
                            prob = c(performance_impact$voluntary, performance_impact$performance, 
                                   performance_impact$restructuring, performance_impact$other))
        
        if (reason_type == "voluntary") {
          reason <- sample(c("Better opportunity elsewhere", "Career advancement", "Relocation", 
                           "Family reasons", "Return to school", "Starting own business"), 1)
        } else if (reason_type == "performance") {
          reason <- sample(c("Performance issues", "Policy violations"), 1)
        } else if (reason_type == "restructuring") {
          reason <- "Restructuring"
        } else {
          reason <- sample(c("Retirement", "Health issues", "Job dissatisfaction"), 1)
        }
        
        turnover_data_list[[length(turnover_data_list) + 1]] <- data.frame(
          employee_id = emp_data$employee_id[i],
          name = paste(emp_data$first_name[i], emp_data$last_name[i]),
          department = emp_data$department[i],
          level = emp_data$level[i],
          separation_date = sample(seq(as.Date("2023-01-01"), as.Date("2024-12-31"), by = "day"), 1),
          reason = reason,
          reason_type = reason_type
        )
        
        emp_data$status[i] <- "Separated"
      }
      
      turnover_df <- do.call(rbind, turnover_data_list)
      
      # Store data
      employee_data(emp_data)
      turnover_data(turnover_df)
    })
    
    # Outputs
    output$total_emp_count <- renderValueBox({
      req(employee_data())
      valueBox(
        nrow(employee_data()),
        "Total Employees",
        color = "blue"
      )
    })
    
    output$active_emp_count <- renderValueBox({
      req(employee_data())
      valueBox(
        sum(employee_data()$status == "Active"),
        "Active Employees",
        color = "green"
      )
    })
    
    output$new_hires_count <- renderValueBox({
      req(employee_data())
      recent_hires <- sum(employee_data()$hire_date >= as.Date("2024-01-01"))
      valueBox(
        recent_hires,
        "New Hires (2024)",
        color = "purple"
      )
    })
    
    output$separations_count <- renderValueBox({
      req(turnover_data())
      valueBox(
        nrow(turnover_data()),
        "Separations",
        color = "red"
      )
    })
    
    output$dept_distribution <- renderPlotly({
      req(employee_data())
      dept_counts <- employee_data() %>%
        group_by(department) %>%
        summarise(count = n()) %>%
        arrange(desc(count))
      
      plot_ly(dept_counts, x = ~department, y = ~count, type = 'bar',
              marker = list(color = '#2E86AB')) %>%
        layout(title = "Employee Distribution by Department",
               xaxis = list(title = "Department"),
               yaxis = list(title = "Number of Employees"))
    })
    
    output$level_distribution <- renderPlotly({
      req(employee_data())
      level_counts <- employee_data() %>%
        group_by(level) %>%
        summarise(count = n()) %>%
        arrange(factor(level, levels = c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")))
      
      plot_ly(level_counts, x = ~level, y = ~count, type = 'bar',
              marker = list(color = '#A23B72')) %>%
        layout(title = "Employee Distribution by Level",
               xaxis = list(title = "Level"),
               yaxis = list(title = "Number of Employees"))
    })
    
    output$turnover_trend <- renderPlotly({
      req(turnover_data())
      monthly_turnover <- turnover_data() %>%
        mutate(month = format(separation_date, "%Y-%m")) %>%
        group_by(month) %>%
        summarise(count = n()) %>%
        arrange(month)
      
      plot_ly(monthly_turnover, x = ~month, y = ~count, type = 'scatter', mode = 'lines+markers',
              line = list(color = '#F18F01', width = 3),
              marker = list(size = 8, color = '#F18F01')) %>%
        layout(title = "Monthly Turnover Trend",
               xaxis = list(title = "Month"),
               yaxis = list(title = "Number of Separations"))
    })
    
    output$turnover_reasons <- renderPlotly({
      req(turnover_data())
      reason_counts <- turnover_data() %>%
        group_by(reason) %>%
        summarise(count = n()) %>%
        arrange(desc(count))
      
      plot_ly(reason_counts, labels = ~reason, values = ~count, type = 'pie',
              marker = list(colors = c('#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFE66D', '#FF6B6B'))) %>%
        layout(title = "Turnover Reasons")
    })
    
    output$turnover_by_dept <- renderPlotly({
      req(turnover_data())
      dept_turnover <- turnover_data() %>%
        group_by(department) %>%
        summarise(count = n()) %>%
        arrange(desc(count))
      
      plot_ly(dept_turnover, x = ~department, y = ~count, type = 'bar',
              marker = list(color = '#C73E1D')) %>%
        layout(title = "Turnover by Department",
               xaxis = list(title = "Department"),
               yaxis = list(title = "Number of Separations"))
    })
    
    output$performance_dist <- renderPlotly({
      req(employee_data())
      plot_ly(employee_data(), x = ~performance_rating, type = 'histogram',
              marker = list(color = '#2E86AB', opacity = 0.7)) %>%
        layout(title = "Performance Rating Distribution",
               xaxis = list(title = "Performance Rating"),
               yaxis = list(title = "Number of Employees"))
    })
    
    output$performance_by_dept <- renderPlotly({
      req(employee_data())
      dept_performance <- employee_data() %>%
        group_by(department) %>%
        summarise(avg_performance = mean(performance_rating, na.rm = TRUE)) %>%
        arrange(desc(avg_performance))
      
      plot_ly(dept_performance, x = ~department, y = ~avg_performance, type = 'bar',
              marker = list(color = '#A23B72')) %>%
        layout(title = "Average Performance by Department",
               xaxis = list(title = "Department"),
               yaxis = list(title = "Average Performance Rating"))
    })
    
    output$performance_table <- renderDT({
      req(employee_data())
      datatable(employee_data() %>%
                  select(employee_id, first_name, last_name, department, level, performance_rating, salary) %>%
                  mutate(performance_rating = round(performance_rating, 2),
                         salary = round(salary, 0)) %>%
                  rename(
                    "ID" = employee_id,
                    "First Name" = first_name,
                    "Last Name" = last_name,
                    "Department" = department,
                    "Level" = level,
                    "Performance" = performance_rating,
                    "Salary ($)" = salary
                  ),
                options = list(pageLength = 15, scrollX = TRUE))
    })
    
    output$employee_table <- renderDT({
      req(employee_data())
      datatable(employee_data() %>%
                  mutate(salary = round(salary, 0)) %>%
                  rename(
                    "ID" = employee_id,
                    "First Name" = first_name,
                    "Last Name" = last_name,
                    "Department" = department,
                    "Level" = level,
                    "Hire Date" = hire_date,
                    "Salary ($)" = salary,
                    "Performance" = performance_rating,
                    "Absent Days" = absenteeism_days,
                    "Status" = status
                  ),
                options = list(pageLength = 20, scrollX = TRUE))
    })
    
    # Demographics outputs
    output$demographics_summary <- renderPrint({
      req(employee_data())
      data <- employee_data()
      
      cat("=== DEMOGRAPHICS SUMMARY ===\n\n")
      
      # Gender summary
      gender_summary <- table(data$gender)
      gender_pct <- round(prop.table(gender_summary) * 100, 1)
      cat("GENDER DISTRIBUTION:\n")
      for (i in 1:length(gender_summary)) {
        cat(names(gender_summary)[i], ": ", gender_summary[i], " (", gender_pct[i], "%)\n", sep = "")
      }
      cat("\n")
      
      # Age summary
      cat("AGE STATISTICS:\n")
      cat("Mean age: ", round(mean(data$age, na.rm = TRUE), 1), " years\n")
      cat("Median age: ", round(median(data$age, na.rm = TRUE), 1), " years\n")
      cat("Age range: ", min(data$age, na.rm = TRUE), " - ", max(data$age, na.rm = TRUE), " years\n\n")
      
      # Education summary
      education_summary <- table(data$education)
      education_pct <- round(prop.table(education_summary) * 100, 1)
      cat("EDUCATION DISTRIBUTION:\n")
      for (i in 1:length(education_summary)) {
        cat(names(education_summary)[i], ": ", education_summary[i], " (", education_pct[i], "%)\n", sep = "")
      }
      cat("\n")
      
      # Ethnicity summary
      ethnicity_summary <- table(data$ethnicity)
      ethnicity_pct <- round(prop.table(ethnicity_summary) * 100, 1)
      cat("ETHNICITY DISTRIBUTION:\n")
      for (i in 1:length(ethnicity_summary)) {
        cat(names(ethnicity_summary)[i], ": ", ethnicity_summary[i], " (", ethnicity_pct[i], "%)\n", sep = "")
      }
    })
    
    output$age_distribution <- renderPlotly({
      req(employee_data())
      plot_ly(employee_data(), x = ~age, type = 'histogram',
              marker = list(color = '#2E86AB', opacity = 0.7)) %>%
        layout(title = "Age Distribution",
               xaxis = list(title = "Age"),
               yaxis = list(title = "Number of Employees"))
    })
    
    output$gender_distribution <- renderPlotly({
      req(employee_data())
      gender_counts <- employee_data() %>%
        group_by(gender) %>%
        summarise(count = n()) %>%
        arrange(desc(count))
      
      plot_ly(gender_counts, labels = ~gender, values = ~count, type = 'pie',
              marker = list(colors = c('#FF6B6B', '#4ECDC4', '#45B7D1'))) %>%
        layout(title = "Gender Distribution")
    })
    
    output$dept_gender_distribution <- renderPlotly({
      req(employee_data())
      dept_gender <- employee_data() %>%
        group_by(department, gender) %>%
        summarise(count = n(), .groups = 'drop') %>%
        arrange(department, desc(count))
      
      plot_ly(dept_gender, x = ~department, y = ~count, color = ~gender, type = 'bar') %>%
        layout(title = "Department Distribution by Gender",
               xaxis = list(title = "Department"),
               yaxis = list(title = "Number of Employees"),
               barmode = 'group')
    })
    
    output$level_gender_distribution <- renderPlotly({
      req(employee_data())
      level_gender <- employee_data() %>%
        group_by(level, gender) %>%
        summarise(count = n(), .groups = 'drop') %>%
        arrange(factor(level, levels = c("Entry", "Intermediate", "Senior", "Manager", "Director", "Executive")), desc(count))
      
      plot_ly(level_gender, x = ~level, y = ~count, color = ~gender, type = 'bar') %>%
        layout(title = "Level Distribution by Gender",
               xaxis = list(title = "Level"),
               yaxis = list(title = "Number of Employees"),
               barmode = 'group')
    })
    
    output$salary_gender_box <- renderPlotly({
      req(employee_data())
      # Box plot without whiskers
      plot_ly(employee_data(), x = ~gender, y = ~salary, type = 'box',
              boxpoints = FALSE, whiskerwidth = 0) %>%
        layout(title = "Salary Distribution by Gender",
               xaxis = list(title = "Gender"),
               yaxis = list(title = "Salary ($)"))
    })
    
    output$performance_gender_box <- renderPlotly({
      req(employee_data())
      # Box plot without whiskers
      plot_ly(employee_data(), x = ~gender, y = ~performance_rating, type = 'box',
              boxpoints = FALSE, whiskerwidth = 0) %>%
        layout(title = "Performance Rating by Gender",
               xaxis = list(title = "Gender"),
               yaxis = list(title = "Performance Rating"))
    })
    
    output$demographics_table <- renderDT({
      req(employee_data())
      datatable(employee_data() %>%
                  select(employee_id, first_name, last_name, department, level, 
                         gender, age, education, ethnicity, salary, performance_rating) %>%
                  mutate(salary = round(salary, 0),
                         age = round(age, 0)) %>%
                  rename(
                    "ID" = employee_id,
                    "First Name" = first_name,
                    "Last Name" = last_name,
                    "Department" = department,
                    "Level" = level,
                    "Gender" = gender,
                    "Age" = age,
                    "Education" = education,
                    "Ethnicity" = ethnicity,
                    "Salary ($)" = salary,
                    "Performance" = performance_rating
                  ),
                options = list(pageLength = 15, scrollX = TRUE))
    })
    
    # Download handlers
    output$download_csv <- downloadHandler(
      filename = function() {
        paste("employee_data_", format(Sys.Date(), "%Y%m%d"), ".csv", sep = "")
      },
      content = function(file) {
        req(employee_data())
        write.csv(employee_data(), file, row.names = FALSE)
      }
    )
    
    output$download_excel <- downloadHandler(
      filename = function() {
        paste("employee_data_", format(Sys.Date(), "%Y%m%d"), ".xlsx", sep = "")
      },
      content = function(file) {
        req(employee_data())
        library(writexl)
        write_xlsx(employee_data(), file)
      }
    )
    
    # Return reactive values for use in main app
    list(
      employee_data = employee_data,
      turnover_data = turnover_data
    )
  })
} 