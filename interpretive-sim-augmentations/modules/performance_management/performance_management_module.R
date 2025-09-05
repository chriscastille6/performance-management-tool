# Performance Management Module
# This module provides 9-box performance matrix analysis, role-play simulations,
# and performance appraisal incident integration for educational purposes

library(shiny)
library(shinydashboard)
library(plotly)
library(dplyr)
library(DT)
library(rmarkdown)
library(knitr)

# UI Component for Performance Management Module
performance_management_ui <- function(id) {
  ns <- NS(id)
  
  tagList(
    # Custom CSS for 9-box styling
    tags$head(
      tags$style(HTML("
        .nine-box-container {
          background: white;
          border-radius: 8px;
          padding: 20px;
          box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .appraisal-card {
          background: #f8f9fa;
          border: 1px solid #dee2e6;
          border-radius: 5px;
          padding: 15px;
          margin: 10px 0;
        }
        .outcome-box {
          background: #e3f2fd;
          border-left: 4px solid #2196f3;
          padding: 15px;
          margin: 10px 0;
        }
        .role-play-section {
          background: #fff3e0;
          border: 1px solid #ffb74d;
          border-radius: 5px;
          padding: 15px;
          margin: 10px 0;
        }
      "))
    ),
    
    # Tab structure
    tabsetPanel(
      id = ns("main_tabs"),
      
      # Tab 1: Performance Appraisal System Setup
      tabPanel("Step 1: Appraisal System Setup",
        fluidRow(
          box(
            title = "Incident 5: Performance Appraisal System Selection",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            div(class = "appraisal-card",
              h4("Instructions"),
              p("The CEO has instructed you to recommend a system of performance appraisal for all supervisors and managers. 
                Select one appraiser option and one appraisal method below."),
              br(),
              
              # Appraiser Selection
              h4("Step 1: Select Appraiser"),
              radioButtons(ns("appraiser_selection"), 
                          label = NULL,
                          choices = list(
                            "1. Supervisor" = "supervisor",
                            "2. Supervisor and subordinates" = "supervisor_subordinates", 
                            "3. Supervisor and self" = "supervisor_self",
                            "4. Supervisor, subordinates, and self" = "supervisor_subordinates_self"
                          ),
                          selected = character(0)),
              br(),
              
              # Appraisal Method Selection  
              h4("Step 2: Select Appraisal Method"),
              radioButtons(ns("method_selection"),
                          label = NULL, 
                          choices = list(
                            "1. Psychological Appraisals" = "psychological",
                            "2. Critical Incident Appraisals" = "critical_incident",
                            "3. Management By Objectives (MBO)" = "mbo",
                            "4. Behaviorally Anchored Rating Scales (BARS)" = "bars"
                          ),
                          selected = character(0)),
              br(),
              
              actionButton(ns("confirm_selections"), "Confirm Selections", 
                          class = "btn-primary", style = "margin-top: 10px;")
            )
          )
        ),
        
        # Outcome Display
        fluidRow(
          conditionalPanel(
            condition = paste0("input.", ns("confirm_selections"), " > 0"),
            ns = ns,
            box(
              title = "Selection Outcome",
              status = "success", 
              solidHeader = TRUE,
              width = 12,
              div(class = "outcome-box",
                h4("Your Selections:"),
                textOutput(ns("selection_summary")),
                br(),
                h4("Outcome:"),
                textOutput(ns("outcome_text"))
              )
            )
          )
        )
      ),
      
      # Tab 2: 9-Box Performance Matrix
      tabPanel("Step 2: 9-Box Performance Matrix",
        fluidRow(
          # Controls
          box(
            title = "Employee Segmentation Controls",
            status = "primary",
            solidHeader = TRUE,
            width = 4,
            
            radioButtons(ns("employee_filter"),
                        "Employee Group:",
                        choices = list(
                          "All Employees" = "all",
                          "Supervisory Roles (Levels 2-5)" = "supervisory"
                        ),
                        selected = "all"),
            
            selectInput(ns("department_filter"),
                       "Department Filter:",
                       choices = c("All Departments" = "all"),
                       selected = "all"),
            
            br(),
            actionButton(ns("generate_employee_data"), "Generate Employee Data", 
                        class = "btn-primary"),
            br(), br(),
            
            # Employee count summary
            conditionalPanel(
              condition = paste0("input.", ns("generate_employee_data"), " > 0"),
              ns = ns,
              h4("Employee Summary:"),
              valueBoxOutput(ns("total_employees"), width = 12),
              valueBoxOutput(ns("supervisory_employees"), width = 12)
            )
          ),
          
          # 9-Box Matrix
          box(
            title = "9-Box Performance Matrix",
            status = "info",
            solidHeader = TRUE,
            width = 8,
            div(class = "nine-box-container",
              plotlyOutput(ns("nine_box_plot"), height = "500px")
            )
          )
        ),
        
        # Employee Details Table
        fluidRow(
          box(
            title = "Employee Details",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            DT::dataTableOutput(ns("employee_details_table"))
          )
        )
      ),
      
      # Tab 3: Random Role Assignment
      tabPanel("Step 3: Random Role Assignment",
        fluidRow(
          box(
            title = "Student Registration & Random Role Assignment",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            
            p(strong("Step 3:"), "Enter student names to receive random role assignments and employee scenarios."),
            hr(),
            
            conditionalPanel(
              condition = paste0("input.", ns("confirm_selections"), " > 0 && input.", ns("generate_employee_data"), " > 0"),
              ns = ns,
              
              # Student Registration Section
              fluidRow(
                column(6,
                  div(class = "appraisal-card",
                    h4("👥 Student Registration"),
                    textInput(ns("student1_name"), "Student 1 Name:", placeholder = "Enter first student's name"),
                    textInput(ns("student2_name"), "Student 2 Name:", placeholder = "Enter second student's name"),
                    br(),
                    actionButton(ns("random_assign"), "🎲 Randomly Assign Roles & Scenarios", 
                                class = "btn-primary btn-lg", style = "width: 100%;"),
                    br(), br(),
                    div(id = ns("assignment_note"),
                      p(em("Note: Each student will get a chance to be both supervisor and subordinate through role reversal."))
                    )
                  )
                ),
                column(6,
                  # Assignment Results (shown after random assignment)
                  conditionalPanel(
                    condition = paste0("input.", ns("random_assign"), " > 0"),
                    ns = ns,
                    div(class = "appraisal-card", style = "background: #f0f8ff; border: 2px solid #4a90e2;",
                      h4("🎯 Role Assignment Results"),
                      htmlOutput(ns("assignment_results")),
                      br(),
                      actionButton(ns("confirm_assignments"), "✅ Confirm Assignments", 
                                  class = "btn-success"),
                      hr(),
                      actionButton(ns("reverse_roles"), "🔄 Reverse Roles (Round 2)", 
                                  class = "btn-warning", style = "width: 100%;"),
                      br(), br(),
                      p(em("Confirm assignments to proceed to Step 4 for role-specific guidance."))
                    )
                  )
                )
              )
            ),
            
            conditionalPanel(
              condition = paste0("input.", ns("confirm_selections"), " == 0 || input.", ns("generate_employee_data"), " == 0"),
              ns = ns,
              div(style = "background: #ffebee; padding: 15px; border-radius: 5px;",
                p(strong("Prerequisites:"), "Please complete Steps 1 and 2 first.")
              )
            )
          )
        )
      ),
      
      # Tab 4: Development Guidance (Role-Specific)
      tabPanel("Step 4: Development Guidance",
        fluidRow(
          box(
            title = "Role-Specific Development Guidance",
            status = "warning",
            solidHeader = TRUE,
            width = 12,
            
            p(strong("Step 4:"), "Review guidance specific to your assigned role before conducting the role-play."),
            hr(),
            
            conditionalPanel(
              condition = paste0("input.", ns("confirm_assignments"), " > 0"),
              ns = ns,
              
              # Display current round info
              div(class = "appraisal-card", style = "background: #fff3cd; border-left: 4px solid #ffc107;",
                h4("📋 Current Round Information"),
                htmlOutput(ns("current_round_info")),
                hr()
              ),
              
              # Supervisor-specific content
              conditionalPanel(
                condition = "output.is_supervisor",
                ns = ns,
                div(class = "appraisal-card", style = "background: #e8f5e8; border-left: 4px solid #4caf50;",
                  h4("👔 SUPERVISOR MATERIALS (Confidential)"),
                  p(strong("⚠️ This section is for the supervisor only. Do not share with the employee.")),
                  hr(),
                  
                  # Performance Report Downloads
                  div(class = "appraisal-card", style = "background: #f8f9fa;",
                    h5("📊 Performance Reports Download"),
                    p("Download both supervisor and employee reports for your role-play session:"),
                    
                    fluidRow(
                      column(6,
                        h6("👔 Your Supervisor Report"),
                        downloadButton(ns("download_performance_report"), "📄 Supervisor Report", 
                                      class = "btn-success", style = "width: 100%;"),
                        br(), br(),
                        p(style = "font-size: 0.9em;", "Contains coaching guidance and talking points.")
                      ),
                      column(6,
                        h6("👤 Employee Report"),
                        downloadButton(ns("download_employee_report"), "📋 Employee Report", 
                                      class = "btn-warning", style = "width: 100%;"),
                        br(), br(),
                        p(style = "font-size: 0.9em;", "Give this to your employee partner.")
                      )
                    ),
                    
                    div(style = "background: #f8d7da; padding: 15px; border-radius: 5px; border: 1px solid #f5c6cb; margin-top: 15px;",
                      h6("🚨 CRITICAL INSTRUCTION", style = "color: #721c24; margin-bottom: 10px;"),
                      p(style = "color: #721c24; margin-bottom: 5px;", 
                        strong("DO NOT READ the Employee Report!"), 
                        "It contains the specific feedback behaviors and assessment criteria that your employee will be using to evaluate your performance as a supervisor."
                      ),
                      p(style = "color: #721c24; margin-bottom: 0;", 
                        "Both reports contain identical performance data to ensure consistency. Simply download the Employee Report and give it to your employee partner without reading it yourself."
                      )
                    )
                  ),
                  
                  # 9-Box Coaching Strategy
                  div(class = "appraisal-card",
                    h5("🎯 9-Box Coaching Strategy"),
                    htmlOutput(ns("supervisor_coaching_guidance")),
                    br(),
                    h6("Key Coaching Points:"),
                    htmlOutput(ns("coaching_bullet_points"))
                  )
                )
              ),
              
              # Employee-specific content
              conditionalPanel(
                condition = "!output.is_supervisor",
                ns = ns,
                div(class = "appraisal-card", style = "background: #f3e5f5; border-left: 4px solid #9c27b0;",
                  h4("👤 EMPLOYEE OBSERVATION GUIDE"),
                  div(class = "appraisal-card",
                    h5("🔍 Feedback Quality Assessment"),
                    p("During your performance review, observe and evaluate your supervisor's feedback behaviors:"),
                    
                    h6("✅ Look for Good Feedback Behaviors:"),
                    HTML("
                    <ul>
                      <li><strong>Specific Examples:</strong> Is the supervisor referencing clear, specific observations and incidents?</li>
                      <li><strong>Data-Based:</strong> Are comments tied to concrete performance data from your appraisal method?</li>
                      <li><strong>Balanced Approach:</strong> Does the supervisor discuss both strengths and development areas?</li>
                      <li><strong>Active Listening:</strong> Does the supervisor listen to your responses and ask follow-up questions?</li>
                      <li><strong>Forward-Looking:</strong> Are development goals and next steps clearly discussed?</li>
                      <li><strong>Respectful Tone:</strong> Is the conversation conducted professionally and constructively?</li>
                    </ul>
                    "),
                    
                    h6("❌ Watch for Poor Feedback Behaviors:"),
                    HTML("
                    <ul>
                      <li><strong>Vague Comments:</strong> General statements without specific examples</li>
                      <li><strong>Personal Attacks:</strong> Focus on personality rather than behavior/performance</li>
                      <li><strong>One-Way Communication:</strong> Supervisor talks without seeking your input</li>
                      <li><strong>Lack of Documentation:</strong> No reference to actual performance data</li>
                      <li><strong>Rushed Delivery:</strong> Important feedback delivered too quickly</li>
                    </ul>
                    "),
                    
                    h6("📝 Your Role During the Review:"),
                    HTML("
                    <ul>
                      <li><strong>Ask Questions:</strong> Seek clarification on feedback and development opportunities</li>
                      <li><strong>Share Perspective:</strong> Provide your view on performance and challenges</li>
                      <li><strong>Take Notes:</strong> Document key points and action items</li>
                      <li><strong>Stay Engaged:</strong> Maintain professional demeanor and active participation</li>
                    </ul>
                    ")
                  )
                )
              )
            ),
            
            conditionalPanel(
              condition = paste0("input.", ns("confirm_role_assignment"), " == 0"),
              ns = ns,
              div(style = "background: #ffebee; padding: 15px; border-radius: 5px;",
                p(strong("Prerequisites:"), "Please complete Step 3 (Role Assignment) first.")
              )
            )
          )
        )
      ),
      
      # Tab 5: Structured Role-Play Execution & Assessment
      tabPanel("Step 5: Role-Play Execution & Assessment",
        # Session Status & Controls
        fluidRow(
          conditionalPanel(
            condition = paste0("input.", ns("confirm_assignments"), " > 0"),
            ns = ns,
            box(
              title = "Role-Play Session Control Center",
              status = "warning",
              solidHeader = TRUE,
              width = 12,
              
              htmlOutput(ns("session_status")),
              hr(),
              
              fluidRow(
                column(3,
                  actionButton(ns("start_session"), "🎬 Start Performance Review", 
                              class = "btn-success btn-lg", style = "width: 100%;")
                ),
                column(3,
                  downloadButton(ns("download_session_materials"), "📄 Download Materials", 
                                class = "btn-info btn-lg", style = "width: 100%;")
                ),
                column(3,
                  conditionalPanel(
                    condition = paste0("input.", ns("complete_session"), " > 0"),
                    ns = ns,
                    actionButton(ns("switch_round"), "🔄 Switch to Round 2", 
                                class = "btn-warning btn-lg", style = "width: 100%;")
                  )
                ),
                column(3,
                  conditionalPanel(
                    condition = paste0("input.", ns("complete_session"), " > 0"),
                    ns = ns,
                    downloadButton(ns("download_final_report"), "📊 Final Report", 
                                  class = "btn-primary btn-lg", style = "width: 100%;")
                  )
                )
              )
            )
          )
        ),
        
        # Active Role-Play Interface
        fluidRow(
          conditionalPanel(
            condition = paste0("input.", ns("start_session"), " > 0"),
            ns = ns,
            
            # Supervisor Interface
            conditionalPanel(
              condition = "output.current_user_is_supervisor",
              ns = ns,
              box(
                title = "👔 Supervisor: Performance Review Interface",
                status = "success",
                solidHeader = TRUE,
                width = 8,
                
                div(class = "role-play-section",
                  h5("📋 Performance Review Execution Checklist:"),
                  div(id = ns("supervisor_checklist"),
                    HTML("
                    <table class='table table-sm'>
                      <tr>
                        <td><input type='checkbox' id='prep_review'> Reviewed performance report</td>
                        <td><input type='checkbox' id='open_positive'> Opened with positive tone</td>
                      </tr>
                      <tr>
                        <td><input type='checkbox' id='specific_data'> Referenced specific performance data</td>
                        <td><input type='checkbox' id='asked_questions'> Asked open-ended questions</td>
                      </tr>
                      <tr>
                        <td><input type='checkbox' id='acknowledged_strengths'> Acknowledged strengths</td>
                        <td><input type='checkbox' id='development_areas'> Discussed development areas</td>
                      </tr>
                      <tr>
                        <td><input type='checkbox' id='set_goals'> Set clear future goals</td>
                        <td><input type='checkbox' id='positive_close'> Ended with positive next steps</td>
                      </tr>
                    </table>
                    ")
                  ),
                  
                  hr(),
                  h6("🎯 Key Discussion Points for This Employee:"),
                  htmlOutput(ns("supervisor_talking_points")),
                  
                  hr(),
                  h6("⏱️ Suggested Discussion Flow (15-20 minutes):"),
                  HTML("
                  <div class='alert alert-info'>
                    <strong>1. Opening (2-3 min):</strong> Welcome, explain purpose, set positive tone<br>
                    <strong>2. Performance Review (8-10 min):</strong> Discuss specific data, examples, achievements<br>
                    <strong>3. Employee Input (3-5 min):</strong> Ask for their perspective, listen actively<br>
                    <strong>4. Development Planning (4-5 min):</strong> Set goals, discuss support needed
                  </div>
                  ")
                )
              )
            ),
            
            # Employee Interface
            conditionalPanel(
              condition = "!output.current_user_is_supervisor",
              ns = ns,
              box(
                title = "👤 Employee: Feedback Assessment Interface",
                status = "info",
                solidHeader = TRUE,
                width = 8,
                
                div(class = "role-play-section",
                  h5("🔍 Supervisor Feedback Quality Scorecard:"),
                  div(id = ns("feedback_scorecard"),
                    HTML("
                    <table class='table table-bordered'>
                      <thead>
                        <tr><th>Feedback Behavior</th><th>Excellent</th><th>Good</th><th>Needs Improvement</th><th>Notes</th></tr>
                      </thead>
                      <tbody>
                        <tr>
                          <td><strong>Used specific examples</strong></td>
                          <td><input type='radio' name='specific_examples' value='excellent'></td>
                          <td><input type='radio' name='specific_examples' value='good'></td>
                          <td><input type='radio' name='specific_examples' value='needs_improvement'></td>
                          <td><input type='text' placeholder='Notes...' style='width: 120px;'></td>
                        </tr>
                        <tr>
                          <td><strong>Demonstrated active listening</strong></td>
                          <td><input type='radio' name='active_listening' value='excellent'></td>
                          <td><input type='radio' name='active_listening' value='good'></td>
                          <td><input type='radio' name='active_listening' value='needs_improvement'></td>
                          <td><input type='text' placeholder='Notes...' style='width: 120px;'></td>
                        </tr>
                        <tr>
                          <td><strong>Balanced strengths/development</strong></td>
                          <td><input type='radio' name='balanced_feedback' value='excellent'></td>
                          <td><input type='radio' name='balanced_feedback' value='good'></td>
                          <td><input type='radio' name='balanced_feedback' value='needs_improvement'></td>
                          <td><input type='text' placeholder='Notes...' style='width: 120px;'></td>
                        </tr>
                        <tr>
                          <td><strong>Sought my input/perspective</strong></td>
                          <td><input type='radio' name='sought_input' value='excellent'></td>
                          <td><input type='radio' name='sought_input' value='good'></td>
                          <td><input type='radio' name='sought_input' value='needs_improvement'></td>
                          <td><input type='text' placeholder='Notes...' style='width: 120px;'></td>
                        </tr>
                        <tr>
                          <td><strong>Set clear, actionable goals</strong></td>
                          <td><input type='radio' name='clear_goals' value='excellent'></td>
                          <td><input type='radio' name='clear_goals' value='good'></td>
                          <td><input type='radio' name='clear_goals' value='needs_improvement'></td>
                          <td><input type='text' placeholder='Notes...' style='width: 120px;'></td>
                        </tr>
                      </tbody>
                    </table>
                    ")
                  ),
                  
                  hr(),
                  h6("📝 Your Active Participation Checklist:"),
                  HTML("
                  <div id='employee-participation'>
                    <input type='checkbox'> Asked clarifying questions about feedback<br>
                    <input type='checkbox'> Shared my perspective on performance and challenges<br>
                    <input type='checkbox'> Discussed career goals and development interests<br>
                    <input type='checkbox'> Actively participated in goal-setting discussion<br>
                    <input type='checkbox'> Committed to specific development actions<br>
                  </div>
                  ")
                )
              )
            ),
            
            # Performance Data Display (visible to both)
            box(
              title = "📊 Performance Review Data",
              status = "primary",
              solidHeader = TRUE,
              width = 4,
              
              htmlOutput(ns("session_performance_data")),
              
              hr(),
              div(style = "background: #f8f9fa; padding: 10px; border-radius: 5px;",
                conditionalPanel(
                  condition = "output.current_user_is_supervisor",
                  ns = ns,
                  p(strong("Supervisor:"), "Use this data as evidence for your feedback. Reference specific examples and metrics throughout the discussion.")
                ),
                conditionalPanel(
                  condition = "!output.current_user_is_supervisor",
                  ns = ns,
                  p(strong("Employee:"), "This represents your performance information that the supervisor should be referencing during the review.")
                )
              )
            )
          )
        ),
        
        # Session Completion & Learning Assessment
        fluidRow(
          conditionalPanel(
            condition = paste0("input.", ns("start_session"), " > 0"),
            ns = ns,
            box(
              title = "📝 Session Completion & Learning Assessment",
              status = "primary",
              solidHeader = TRUE, 
              width = 12,
              
              fluidRow(
                column(6,
                  h5("Performance Review Outcomes:"),
                  textAreaInput(ns("review_summary"),
                               "Key Discussion Points Covered:",
                               placeholder = "What were the main topics discussed during the review?",
                               rows = 3),
                  
                  textAreaInput(ns("development_commitments"),
                               "Employee Development Commitments:",
                               placeholder = "What specific actions did the employee commit to?",
                               rows = 3),
                  
                  textAreaInput(ns("supervisor_support"),
                               "Supervisor Follow-up Support:",
                               placeholder = "What will the supervisor do to support the employee's development?",
                               rows = 3)
                ),
                column(6,
                  h5("Learning Reflection & Assessment:"),
                  textAreaInput(ns("learning_insights"),
                               "Key Learning Insights:",
                               placeholder = "What did you learn about performance management, feedback delivery, or receiving feedback?",
                               rows = 4),
                  
                  textAreaInput(ns("method_effectiveness"),
                               "Effectiveness of Selected Appraisal Method:",
                               placeholder = "How well did the chosen appraisal method work for this discussion?",
                               rows = 3),
                  
                  textAreaInput(ns("improvement_areas"),
                               "Areas for Improvement:",
                               placeholder = "What would you do differently in your next performance review?",
                               rows = 3)
                )
              ),
              
              hr(),
              fluidRow(
                column(4,
                  actionButton(ns("complete_session"), "✅ Complete This Session", 
                              class = "btn-success btn-lg", style = "width: 100%;")
                ),
                column(4,
                  conditionalPanel(
                    condition = "output.show_round2_button",
                    ns = ns,
                    actionButton(ns("proceed_round2"), "🔄 Proceed to Round 2", 
                                class = "btn-warning btn-lg", style = "width: 100%;")
                  )
                ),
                column(4,
                  downloadButton(ns("download_session_report"), "📄 Download Session Report", 
                                class = "btn-info btn-lg", style = "width: 100%;")
                )
              ),
              
              # Round Completion Summary
              conditionalPanel(
                condition = paste0("input.", ns("complete_session"), " > 0"),
                ns = ns,
                div(style = "background: #d4edda; padding: 15px; border-radius: 5px; margin-top: 15px;",
                  h6("🎉 Session Completed Successfully!"),
                  htmlOutput(ns("session_completion_summary"))
                )
              )
            )
          )
        )
      ),
      
      # About Tab
      tabPanel("About",
        fluidRow(
          box(
            title = "About the Performance Management Tool",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            
            h3("🎯 Educational Purpose"),
            p("This Performance Management Tool is designed to provide experiential learning in performance management skills through realistic role-play scenarios. Students learn to conduct effective performance reviews from both supervisor and employee perspectives."),
            
            hr(),
            
            h3("🎓 Key Learning Outcomes"),
            tags$ul(
              tags$li(strong("Performance Review Skills:"), "Practice delivering constructive feedback using professional appraisal methods"),
              tags$li(strong("Feedback Assessment:"), "Learn to evaluate feedback quality using evidence-based criteria"),
              tags$li(strong("Multiple Perspectives:"), "Experience both supervisor and employee roles through role reversal"),
              tags$li(strong("Method Application:"), "Apply different appraisal approaches (MBO, Critical Incident, BARS, Psychological)"),
              tags$li(strong("Professional Development:"), "Develop workplace-ready performance management skills")
            ),
            
            hr(),
            
            h3("⚙️ Technical Features"),
            tags$ul(
              tags$li("Interactive 9-box performance matrix with employee segmentation"),
              tags$li("Random role assignment with authentic employee profiles"),
              tags$li("Method-specific performance data generation"),
              tags$li("Dual PDF system with supervisor and employee materials"),
              tags$li("Real-time assessment and feedback frameworks"),
              tags$li("Comprehensive learning documentation and reporting")
            ),
            
            hr(),
            
            h3("🤖 Development Acknowledgment"),
            div(style = "background: #f8f9fa; padding: 15px; border-radius: 5px; border-left: 4px solid #007bff;",
              p(strong("AI-Assisted Development:"), "This application was developed with significant assistance from Claude AI (Anthropic). The AI contributed to:"),
              tags$ul(
                tags$li("Application architecture and Shiny module design"),
                tags$li("Educational framework and assessment criteria development"),
                tags$li("User experience optimization and interface design"),
                tags$li("Performance management content and method implementation"),
                tags$li("PDF generation and reporting functionality")
              ),
              p("The collaboration between human expertise in HR education and AI technical capabilities resulted in a comprehensive learning tool that combines pedagogical best practices with modern web application design.")
            ),
            
            hr(),
            
            h3("📂 Source Code & Documentation"),
            p("This project is open source and available for educational use, modification, and enhancement."),
            fluidRow(
              column(6,
                actionButton("github_link", "📖 View on GitHub", 
                           onclick = "window.open('https://github.com/ccastille/Web-apps-for-HRIS', '_blank');",
                           class = "btn-primary btn-lg", style = "width: 100%;")
              ),
              column(6,
                actionButton("documentation_link", "📚 Documentation", 
                           onclick = "window.open('https://github.com/ccastille/Web-apps-for-HRIS/tree/main/interpretive-sim-augmentations/docs', '_blank');",
                           class = "btn-info btn-lg", style = "width: 100%;")
              )
            ),
            
            hr(),
            
            h3("👨‍🎓 Author & Contact"),
            p(strong("Dr. Christopher Castille"), br(),
              "Professor of Management", br(),
              "Nicholls State University", br(),
              tags$a(href = "mailto:christopher.castille@nicholls.edu", "christopher.castille@nicholls.edu")),
            
            hr(),
            
            h3("📝 Citation"),
            div(style = "background: #f1f3f4; padding: 15px; border-radius: 5px; font-family: monospace;",
              "Castille, C. M. (2024). Performance Management Role-Play Tool: An AI-Assisted Educational Application for Experiential Learning in Performance Management. Nicholls State University. Available at: https://github.com/ccastille/Web-apps-for-HRIS"
            ),
            
            hr(),
            
            h3("⚖️ License & Usage"),
            p("This tool is provided for educational purposes. Feel free to use, modify, and enhance for educational applications. Please maintain attribution to the original work and AI assistance acknowledgment."),
            
            p(style = "margin-top: 30px; text-align: center; color: #6c757d; font-size: 0.9em;",
              "Version 1.0 | ", format(Sys.Date(), "%B %Y"), " | Built with R Shiny & Claude AI")
          )
        )
      )
    )
  )
}

# Helper function to generate method-specific performance data
generate_method_specific_data <- function(employee, method) {
  performance_level <- employee$performance_label
  
  if (method == "mbo") {
    # Management By Objectives - Goal achievement data
    if (performance_level == "High") {
      goals_met <- 100
      goals_data <- list(
        "Increase department productivity by 15%" = "Achieved 18% increase",
        "Complete certification training by Q2" = "Completed 2 weeks early", 
        "Reduce customer complaints by 20%" = "Achieved 25% reduction",
        "Mentor 2 junior employees" = "Successfully mentored 3 employees",
        "Lead cross-functional project" = "Project completed on time and under budget"
      )
    } else if (performance_level == "Moderate") {
      goals_met <- 80
      goals_data <- list(
        "Increase department productivity by 15%" = "Achieved 12% increase",
        "Complete certification training by Q2" = "Completed on time",
        "Reduce customer complaints by 20%" = "Achieved 15% reduction", 
        "Mentor 2 junior employees" = "Mentored 2 employees as planned",
        "Lead cross-functional project" = "Project 90% complete, minor delays"
      )
    } else { # Low
      goals_met <- 50
      goals_data <- list(
        "Increase department productivity by 15%" = "Achieved only 6% increase",
        "Complete certification training by Q2" = "Training 75% complete, behind schedule",
        "Reduce customer complaints by 20%" = "Achieved 8% reduction",
        "Mentor 2 junior employees" = "Mentored 1 employee, second assignment pending",
        "Lead cross-functional project" = "Project significantly behind schedule"
      )
    }
    
    return(list(
      type = "MBO",
      goals_met_percentage = goals_met,
      goals_detail = goals_data,
      summary = paste0("Overall goal achievement: ", goals_met, "%")
    ))
    
  } else if (method == "critical_incident") {
    # Critical Incident - Specific behavioral examples
    if (performance_level == "High") {
      incidents <- list(
        positive = c(
          "Stayed late to help a struggling team member complete a critical deadline",
          "Proactively identified and resolved a system issue before it affected customers",
          "Took initiative to streamline the monthly reporting process, saving 10 hours",
          "Effectively de-escalated a difficult customer situation, retaining the account"
        ),
        negative = c(
          "Occasionally takes on too many tasks, leading to minor oversight on details"
        )
      )
    } else if (performance_level == "Moderate") {
      incidents <- list(
        positive = c(
          "Consistently meets deadlines and produces quality work",
          "Collaborates well with team members on projects",
          "Responded appropriately to customer inquiries within service standards"
        ),
        negative = c(
          "Needed reminder to complete monthly status reports on time",
          "Hesitant to take on additional responsibilities when offered"
        )
      )
    } else { # Low
      incidents <- list(
        positive = c(
          "Shows willingness to learn when provided with clear instructions",
          "Maintains professional demeanor with colleagues"
        ),
        negative = c(
          "Missed three important deadlines in the past quarter",
          "Required multiple reminders to submit required documentation",
          "Avoided taking leadership role in team project when opportunity arose",
          "Customer complaint about slow response time to service request"
        )
      )
    }
    
    return(list(
      type = "Critical Incident",
      positive_incidents = incidents$positive,
      negative_incidents = incidents$negative,
      summary = paste0("Performance level: ", performance_level, " - Based on documented incidents over past 6 months")
    ))
    
  } else if (method == "bars") {
    # Behaviorally Anchored Rating Scales - Specific behavioral ratings
    behaviors <- list(
      "Communication Skills" = if (performance_level == "High") {
        list(rating = 4.5, description = "Consistently communicates clearly and effectively, proactively shares information")
      } else if (performance_level == "Moderate") {
        list(rating = 3.0, description = "Generally communicates well, occasionally needs clarification")
      } else {
        list(rating = 2.0, description = "Communication often unclear, requires frequent follow-up")
      },
      
      "Problem Solving" = if (performance_level == "High") {
        list(rating = 4.8, description = "Quickly identifies root causes and develops innovative solutions")
      } else if (performance_level == "Moderate") {
        list(rating = 3.2, description = "Solves routine problems effectively, may need guidance on complex issues")
      } else {
        list(rating = 2.2, description = "Struggles with problem identification, requires significant support")
      },
      
      "Time Management" = if (performance_level == "High") {
        list(rating = 4.6, description = "Excellent prioritization skills, consistently meets all deadlines")
      } else if (performance_level == "Moderate") {
        list(rating = 3.1, description = "Generally manages time well, occasional deadline challenges")
      } else {
        list(rating = 2.1, description = "Poor time management, frequently misses deadlines")
      },
      
      "Initiative" = if (performance_level == "High") {
        list(rating = 4.7, description = "Proactively identifies opportunities and takes action without prompting")
      } else if (performance_level == "Moderate") {
        list(rating = 3.0, description = "Shows initiative when encouraged, follows through on assignments")
      } else {
        list(rating = 2.0, description = "Rarely takes initiative, waits for detailed instructions")
      }
    )
    
    avg_rating <- round(mean(sapply(behaviors, function(x) x$rating)), 1)
    
    return(list(
      type = "BARS",
      behavioral_ratings = behaviors,
      overall_rating = avg_rating,
      summary = paste0("Overall BARS rating: ", avg_rating, "/5.0 (", performance_level, " performer)")
    ))
    
  } else if (method == "psychological") {
    # Psychological Appraisals - Personality and cognitive assessments
    if (performance_level == "High") {
      psych_profile <- list(
        cognitive_ability = "Above average analytical thinking and problem-solving skills",
        personality_traits = "High conscientiousness, strong achievement orientation, good emotional regulation",
        leadership_potential = "Demonstrates natural leadership qualities and influence with peers",
        motivation = "Intrinsically motivated, seeks challenging assignments and growth opportunities",
        stress_management = "Handles pressure well, maintains performance under tight deadlines"
      )
    } else if (performance_level == "Moderate") {
      psych_profile <- list(
        cognitive_ability = "Average analytical skills, processes information methodically",
        personality_traits = "Moderate conscientiousness, prefers structured environments",
        leadership_potential = "Shows potential for team lead roles with development",
        motivation = "Motivated by clear expectations and regular feedback",
        stress_management = "Generally handles normal workload, may struggle under high pressure"
      )
    } else { # Low
      psych_profile <- list(
        cognitive_ability = "May benefit from additional training in analytical thinking",
        personality_traits = "Variable conscientiousness, may lack confidence in decision-making",
        leadership_potential = "Not ready for leadership roles, focus on individual contribution",
        motivation = "Requires external motivation and frequent check-ins",
        stress_management = "Becomes overwhelmed easily, performs best in low-pressure situations"
      )
    }
    
    return(list(
      type = "Psychological Assessment",
      psychological_profile = psych_profile,
      summary = paste0("Psychological assessment indicates ", performance_level, " performance potential with specific development areas identified")
    ))
  }
}

# Helper function to generate HTML display for performance data
generate_performance_display_html <- function(performance_data) {
  if (is.null(performance_data)) return("")
  
  if (performance_data$type == "MBO") {
    goals_html <- paste0(
      "<p><strong>", performance_data$summary, "</strong></p>",
      "<h6>Goal Details:</h6>",
      "<ul>"
    )
    
    for (goal in names(performance_data$goals_detail)) {
      result <- performance_data$goals_detail[[goal]]
      goals_html <- paste0(goals_html, "<li><strong>", goal, ":</strong> ", result, "</li>")
    }
    
    goals_html <- paste0(goals_html, "</ul>")
    return(goals_html)
    
  } else if (performance_data$type == "Critical Incident") {
    incidents_html <- paste0(
      "<p><strong>", performance_data$summary, "</strong></p>",
      "<div style='display: flex; gap: 20px;'>",
      "<div style='flex: 1;'>",
      "<h6 style='color: green;'>✅ Positive Incidents:</h6>",
      "<ul style='font-size: 0.9em;'>"
    )
    
    for (incident in performance_data$positive_incidents) {
      incidents_html <- paste0(incidents_html, "<li>", incident, "</li>")
    }
    
    incidents_html <- paste0(incidents_html, 
      "</ul></div>",
      "<div style='flex: 1;'>",
      "<h6 style='color: orange;'>⚠️ Areas for Improvement:</h6>",
      "<ul style='font-size: 0.9em;'>"
    )
    
    for (incident in performance_data$negative_incidents) {
      incidents_html <- paste0(incidents_html, "<li>", incident, "</li>")
    }
    
    incidents_html <- paste0(incidents_html, "</ul></div></div>")
    return(incidents_html)
    
  } else if (performance_data$type == "BARS") {
    bars_html <- paste0(
      "<p><strong>", performance_data$summary, "</strong></p>",
      "<h6>Behavioral Ratings:</h6>",
      "<div style='display: grid; grid-template-columns: 1fr 1fr; gap: 10px;'>"
    )
    
    for (behavior in names(performance_data$behavioral_ratings)) {
      rating_info <- performance_data$behavioral_ratings[[behavior]]
      bars_html <- paste0(bars_html,
        "<div style='border: 1px solid #ddd; padding: 8px; border-radius: 3px;'>",
        "<strong>", behavior, ":</strong> ", rating_info$rating, "/5.0<br>",
        "<em style='font-size: 0.85em;'>", rating_info$description, "</em>",
        "</div>"
      )
    }
    
    bars_html <- paste0(bars_html, "</div>")
    return(bars_html)
    
  } else if (performance_data$type == "Psychological Assessment") {
    psych_html <- paste0(
      "<p><strong>", performance_data$summary, "</strong></p>",
      "<h6>Assessment Results:</h6>",
      "<div style='background: white; padding: 10px; border-radius: 3px; border: 1px solid #ddd;'>"
    )
    
    for (aspect in names(performance_data$psychological_profile)) {
      assessment <- performance_data$psychological_profile[[aspect]]
      display_name <- switch(aspect,
        "cognitive_ability" = "Cognitive Ability",
        "personality_traits" = "Personality Traits", 
        "leadership_potential" = "Leadership Potential",
        "motivation" = "Motivation Factors",
        "stress_management" = "Stress Management"
      )
      
      psych_html <- paste0(psych_html,
        "<p><strong>", display_name, ":</strong> ", assessment, "</p>"
      )
    }
    
    psych_html <- paste0(psych_html, "</div>")
    return(psych_html)
  }
  
  return("")
}

# Server Component for Performance Management Module
performance_management_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    
    # Reactive values to store data
    values <- reactiveValues(
      employee_data = NULL,
      appraisal_outcome = NULL,
      roleplay_data = NULL,
      assignments = NULL,
      current_round = 1,
      student1_name = NULL,
      student2_name = NULL
    )
    
    # Performance Appraisal Incident Logic
    get_appraisal_outcome <- function(appraiser, method) {
      outcomes <- list(
        # Supervisor outcomes
        "supervisor_psychological" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
        "supervisor_critical_incident" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
        "supervisor_mbo" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
        "supervisor_bars" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
        
        # Supervisor and subordinates outcomes  
        "supervisor_subordinates_psychological" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_critical_incident" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_mbo" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_bars" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        
        # Supervisor and self outcomes (same as supervisor)
        "supervisor_self_psychological" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
        "supervisor_self_critical_incident" = "The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.",
        "supervisor_self_mbo" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
        "supervisor_self_bars" = "The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.",
        
        # Supervisor, subordinates, and self outcomes (same as supervisor and subordinates)
        "supervisor_subordinates_self_psychological" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_self_critical_incident" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_self_mbo" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.",
        "supervisor_subordinates_self_bars" = "Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them."
      )
      
      key <- paste(appraiser, method, sep = "_")
      return(outcomes[[key]] %||% "Outcome not found for this combination.")
    }
    
    # Handle appraisal system confirmation
    observeEvent(input$confirm_selections, {
      req(input$appraiser_selection, input$method_selection)
      
      values$appraisal_outcome <- get_appraisal_outcome(input$appraiser_selection, input$method_selection)
    })
    
    # Display selection summary
    output$selection_summary <- renderText({
      req(input$appraiser_selection, input$method_selection)
      
      appraiser_labels <- list(
        "supervisor" = "Supervisor",
        "supervisor_subordinates" = "Supervisor and subordinates",
        "supervisor_self" = "Supervisor and self", 
        "supervisor_subordinates_self" = "Supervisor, subordinates, and self"
      )
      
      method_labels <- list(
        "psychological" = "Psychological Appraisals",
        "critical_incident" = "Critical Incident Appraisals",
        "mbo" = "Management By Objectives (MBO)",
        "bars" = "Behaviorally Anchored Rating Scales (BARS)"
      )
      
      paste0("Appraiser: ", appraiser_labels[[input$appraiser_selection]], "\n",
             "Method: ", method_labels[[input$method_selection]])
    })
    
    # Display outcome
    output$outcome_text <- renderText({
      values$appraisal_outcome
    })
    
    # Generate employee data with performance and potential ratings
    observeEvent(input$generate_employee_data, {
      
      # Generate realistic employee data
      set.seed(123) # For reproducible results
      n_employees <- 100
      
      # Create employee data structure
      employee_data <- data.frame(
        employee_id = 1:n_employees,
        name = paste("Employee", 1:n_employees),
        department = sample(c("Sales", "Marketing", "Operations", "HR", "Finance", "IT"), 
                           n_employees, replace = TRUE),
        level = sample(1:5, n_employees, replace = TRUE, prob = c(0.4, 0.25, 0.2, 0.1, 0.05)),
        tenure_years = round(runif(n_employees, 0.5, 15), 1),
        performance_rating = sample(1:3, n_employees, replace = TRUE, prob = c(0.2, 0.6, 0.2)),
        potential_rating = sample(1:3, n_employees, replace = TRUE, prob = c(0.25, 0.5, 0.25)),
        salary = round(runif(n_employees, 35000, 120000), 0)
      )
      
      # Add performance and potential labels
      employee_data$performance_label <- factor(employee_data$performance_rating,
                                               levels = 1:3,
                                               labels = c("Low", "Moderate", "High"))
      
      employee_data$potential_label <- factor(employee_data$potential_rating,
                                             levels = 1:3, 
                                             labels = c("Low", "Moderate", "High"))
      
      # Create 9-box position
      employee_data$nine_box_position <- paste(employee_data$performance_label, 
                                              "Performance,", 
                                              employee_data$potential_label, 
                                              "Potential")
      
      values$employee_data <- employee_data
      
      # Update department filter choices
      dept_choices <- c("All Departments" = "all", unique(employee_data$department))
      updateSelectInput(session, "department_filter", choices = dept_choices)
      
      # Update roleplay employee choices for Step 3
      employee_choices <- setNames(employee_data$employee_id, 
                                  paste(employee_data$name, "-", employee_data$nine_box_position))
      updateSelectInput(session, "roleplay_employee", choices = employee_choices)
    })
    
    # Filter employee data based on selections
    filtered_employee_data <- reactive({
      req(values$employee_data)
      
      data <- values$employee_data
      
      # Apply employee group filter
      if (input$employee_filter == "supervisory") {
        data <- data[data$level >= 2 & data$level <= 5, ]
      }
      
      # Apply department filter
      if (input$department_filter != "all") {
        data <- data[data$department == input$department_filter, ]
      }
      
      return(data)
    })
    
    # Employee count outputs
    output$total_employees <- renderValueBox({
      count <- if(is.null(filtered_employee_data())) 0 else nrow(filtered_employee_data())
      valueBox(
        value = count,
        subtitle = "Total Employees",
        icon = icon("users"),
        color = "blue"
      )
    })
    
    output$supervisory_employees <- renderValueBox({
      if(is.null(values$employee_data)) {
        count <- 0
      } else {
        count <- nrow(values$employee_data[values$employee_data$level >= 2 & values$employee_data$level <= 5, ])
      }
      valueBox(
        value = count,
        subtitle = "Supervisory Roles (L2-5)",
        icon = icon("user-tie"),
        color = "green"
      )
    })
    
    # Create professional 9-box plot with percentages and counts
    output$nine_box_plot <- renderPlotly({
      req(filtered_employee_data())
      
      data <- filtered_employee_data()
      total_employees <- nrow(data)
      
      # Calculate counts and percentages for each box
      box_summary <- data %>%
        group_by(performance_rating, potential_rating) %>%
        summarise(
          count = n(),
          percentage = round((n() / total_employees) * 100, 1),
          .groups = 'drop'
        ) %>%
        mutate(
          # Create box labels matching the provided 9-box image
          box_label = case_when(
            performance_rating == 3 & potential_rating == 3 ~ "Star",
            performance_rating == 3 & potential_rating == 2 ~ "High Performer", 
            performance_rating == 3 & potential_rating == 1 ~ "Solid Performer",
            performance_rating == 2 & potential_rating == 3 ~ "High Potential",
            performance_rating == 2 & potential_rating == 2 ~ "Core Player",
            performance_rating == 2 & potential_rating == 1 ~ "Average Performer",
            performance_rating == 1 & potential_rating == 3 ~ "Potential Gem",
            performance_rating == 1 & potential_rating == 2 ~ "Inconsistent Player",
            performance_rating == 1 & potential_rating == 1 ~ "Risk"
          ),
          # Color coding with distinct colors and better logic
          color = case_when(
            performance_rating == 3 & potential_rating == 3 ~ "#4CAF50", # Dark Green - "Star" (best)
            performance_rating == 3 & potential_rating == 2 ~ "#8BC34A", # Medium Green - "High Performer"
            performance_rating == 3 & potential_rating == 1 ~ "#CDDC39", # Light Green - "Solid Performer"
            performance_rating == 2 & potential_rating == 3 ~ "#66BB6A", # Green - "High Potential"
            performance_rating == 2 & potential_rating == 2 ~ "#FFEB3B", # Yellow - "Core Player"
            performance_rating == 2 & potential_rating == 1 ~ "#FFC107", # Amber - "Average Performer"
            performance_rating == 1 & potential_rating == 3 ~ "#FFD54F", # Light Yellow - "Potential Gem"
            performance_rating == 1 & potential_rating == 2 ~ "#FF9800", # Orange - "Inconsistent Player"
            performance_rating == 1 & potential_rating == 1 ~ "#F44336"  # Red - "Risk" (worst)
          )
        )
      
      # Create the base plot with colored rectangles for each box
      p <- plot_ly() %>%
        layout(
          title = list(
            text = "9-Box Performance Matrix",
            font = list(size = 18, color = "#2c3e50")
          ),
          xaxis = list(
            title = list(text = "Current Performance", font = list(size = 14)),
            tickvals = 1:3,
            ticktext = c("Low", "Moderate", "High"),
            range = c(0.5, 3.5),
            showgrid = FALSE,
            zeroline = FALSE
          ),
          yaxis = list(
            title = list(text = "Potential", font = list(size = 14)),
            tickvals = 1:3,
            ticktext = c("Low", "Moderate", "High"), 
            range = c(0.5, 3.5),
            showgrid = FALSE,
            zeroline = FALSE
          ),
          showlegend = FALSE,
          plot_bgcolor = "white",
          paper_bgcolor = "white",
          margin = list(l = 80, r = 80, t = 80, b = 80)
        )
      
      # Add colored rectangles for each box with data
      for(i in 1:nrow(box_summary)) {
        box <- box_summary[i, ]
        
        # Add rectangle for the box
        p <- p %>% add_trace(
          type = "scatter",
          mode = "markers",
          x = box$performance_rating,
          y = box$potential_rating,
          marker = list(
            size = 120,
            color = box$color,
            opacity = 0.7,
            symbol = "square",
            line = list(width = 2, color = "white")
          ),
          hovertemplate = paste0(
            "<b>", box$box_label, "</b><br>",
            "Count: ", box$count, " employees<br>",
            "Percentage: ", box$percentage, "%<br>",
            "<extra></extra>"
          ),
          showlegend = FALSE
        )
        
        # Add text annotations for each box with better readability
        p <- p %>% add_annotations(
          x = box$performance_rating,
          y = box$potential_rating + 0.15,
          text = paste0("<b>", box$box_label, "</b>"),
          showarrow = FALSE,
          font = list(size = 14, color = "#1a1a1a", family = "Arial Black"),
          bgcolor = "rgba(255,255,255,0.8)",
          bordercolor = "rgba(0,0,0,0.3)",
          borderwidth = 1
        )
        
        # Add count annotation with background
        p <- p %>% add_annotations(
          x = box$performance_rating,
          y = box$potential_rating - 0.05,
          text = paste0("<b>", box$count, " employees</b>"),
          showarrow = FALSE,
          font = list(size = 12, color = "#1a1a1a", family = "Arial Bold"),
          bgcolor = "rgba(255,255,255,0.7)",
          bordercolor = "rgba(0,0,0,0.2)",
          borderwidth = 1
        )
        
        # Add percentage annotation with background
        p <- p %>% add_annotations(
          x = box$performance_rating,
          y = box$potential_rating - 0.2,
          text = paste0("<b>", box$percentage, "%</b>"),
          showarrow = FALSE,
          font = list(size = 16, color = "#1a1a1a", family = "Arial Black"),
          bgcolor = "rgba(255,255,255,0.8)",
          bordercolor = "rgba(0,0,0,0.3)",
          borderwidth = 1
        )
      }
      
      # Add employee dots on top of the boxes
      p <- p %>% add_trace(
        data = data,
        x = ~jitter(performance_rating, amount = 0.1),
        y = ~jitter(potential_rating, amount = 0.1),
        type = "scatter",
        mode = "markers",
        marker = list(
          size = 8,
          color = "white",
          opacity = 0.9,
          line = list(width = 1, color = "#2c3e50")
        ),
        text = ~paste("Name:", name, "<br>",
                     "Department:", department, "<br>",
                     "Level:", level, "<br>",
                     "Position:", nine_box_position),
        hovertemplate = "%{text}<extra></extra>",
        showlegend = FALSE
      )
      
      # Add grid lines to separate the boxes
      for(i in 1:2) {
        p <- p %>% add_segments(
          x = i + 0.5, xend = i + 0.5, 
          y = 0.5, yend = 3.5, 
          line = list(color = "#34495e", width = 3),
          showlegend = FALSE,
          hoverinfo = "none"
        )
        p <- p %>% add_segments(
          x = 0.5, xend = 3.5, 
          y = i + 0.5, yend = i + 0.5,
          line = list(color = "#34495e", width = 3),
          showlegend = FALSE,
          hoverinfo = "none"
        )
      }
      
      return(p)
    })
    
    # Employee details table
    output$employee_details_table <- DT::renderDataTable({
      req(filtered_employee_data())
      
      data <- filtered_employee_data() %>%
        select(.data$name, .data$department, .data$level, .data$tenure_years, .data$performance_label, .data$potential_label, .data$nine_box_position, .data$salary)
      
      DT::datatable(
        data,
        options = list(
          pageLength = 15,
          scrollX = TRUE,
          dom = 'Bfrtip'
        ),
        colnames = c("Name", "Department", "Level", "Tenure (Years)", 
                    "Performance", "Potential", "9-Box Position", "Salary")
      )
    })
    
    # Development guidance content
    guidance_content <- list(
      "high_high" = list(
        title = "Star - High Performance, High Potential",
        content = "Has mastered current role and is ready (and anticipating) a new challenge. Next steps are to provide greater scale and/or scope or a new assignment which will stretch them in a significant way or will provide new or missing skills. Retention is critical. These are future leaders of the company."
      ),
      "high_moderate" = list(
        title = "High Performer - High Performance, Moderate Potential", 
        content = "Is exceeding performance expectations and is a good candidate for growth and development. Employee development should focus on specific gaps - i.e. what is needed to broaden or to move to the next level of responsibility."
      ),
      "high_low" = list(
        title = "Solid Performer - High Performance, Low Potential",
        content = "A strong performer but unlikely to move to a higher-level role. Engagement will be important for continued motivation and retention. May be of real value for developing others. Professional, business, or content experts may fall into this box."
      ),
      "moderate_high" = list(
        title = "High Potential - Moderate Performance, High Potential",
        content = "A valuable asset for the future. There is still room for maximizing performance in current role; potential may not be fully realized yet. Focus on increasing performance contribution to 'high' with further assessment of potential for growth."
      ),
      "moderate_moderate" = list(
        title = "Core Player - Moderate Performance, Moderate Potential",
        content = "Has potential for increased accountabilities and is meeting current performance expectations. Development focus: Increase performance contribution to 'high' with further assessment of potential growth."
      ),
      "moderate_low" = list(
        title = "Average Performer - Moderate Performance, Low Potential",
        content = "Consistent contributor, but shows limited potential. Focus on maximizing performance while assessing future potential and/or a more suitable role. May need a plan for a successor. In some cases, if performance declines or is blocked, retention may be reviewed."
      ),
      "low_high" = list(
        title = "Potential Gem - Low Performance, High Potential",
        content = "May be an individual who has recently been promoted and hasn't had the opportunity to demonstrate higher performance. Focus on coaching and a solid development plan. If an individual has been in the role for some time, there may be a serious issue (derailer)."
      ),
      "low_moderate" = list(
        title = "Inconsistent Player - Low Performance, Moderate Potential",
        content = "Shows some potential but performance is considered low. Focus on reasons for low performance and actions to improve it. If there isn't an improvement, potential should be reassessed and a performance improvement plan put in place."
      ),
      "low_low" = list(
        title = "Risk - Low Performance, Low Potential",
        content = "Not meeting performance expectations and demonstrates limited potential. Focus should be on significant performance improvement or finding a more suitable role (internal or external)."
      )
    )
    
    output$guidance_title <- renderText({
      req(input$guidance_position)
      guidance_content[[input$guidance_position]]$title
    })
    
    output$guidance_content <- renderUI({
      req(input$guidance_position)
      HTML(paste0("<p>", guidance_content[[input$guidance_position]]$content, "</p>"))
    })
    
    # Random role assignment
    observeEvent(input$random_assign, {
      req(input$student1_name, input$student2_name, values$employee_data)
      
      # Store student names
      values$student1_name <- input$student1_name
      values$student2_name <- input$student2_name
      
      # Randomly assign supervisor/subordinate roles for Round 1
      roles <- sample(c("supervisor", "employee"), 2)
      
      # Randomly select employees for each round
      available_employees <- values$employee_data
      selected_employees <- sample(nrow(available_employees), 2, replace = FALSE)
      
      values$assignments <- list(
        round1 = list(
          student1 = list(
            name = input$student1_name,
            role = roles[1],
            employee = available_employees[selected_employees[1], ]
          ),
          student2 = list(
            name = input$student2_name, 
            role = roles[2],
            employee = available_employees[selected_employees[2], ]
          )
        ),
        round2 = list(
          student1 = list(
            name = input$student1_name,
            role = ifelse(roles[1] == "supervisor", "employee", "supervisor"),
            employee = available_employees[selected_employees[2], ]  # Swap employees
          ),
          student2 = list(
            name = input$student2_name,
            role = ifelse(roles[2] == "supervisor", "employee", "supervisor"), 
            employee = available_employees[selected_employees[1], ]  # Swap employees
          )
        )
      )
      
      values$current_round <- 1
      showNotification("Random assignments generated! Review and confirm to proceed.", type = "message")
    })
    
    # Display assignment results
    output$assignment_results <- renderUI({
      req(values$assignments)
      
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      HTML(paste0(
        "<h5>Round ", values$current_round, " Assignments:</h5>",
        "<div style='background: #f8f9fa; padding: 10px; border-radius: 5px; margin: 5px 0;'>",
        "<strong>", round_data$student1$name, ":</strong> ", 
        ifelse(round_data$student1$role == "supervisor", "👔 Supervisor", "👤 Employee"), "<br>",
        ifelse(round_data$student1$role == "employee", 
               paste0("Assigned Employee Profile: <em>", round_data$student1$employee$name, 
                     " (", round_data$student1$employee$nine_box_position, ")</em>"), ""),
        "</div>",
        "<div style='background: #f8f9fa; padding: 10px; border-radius: 5px; margin: 5px 0;'>",
        "<strong>", round_data$student2$name, ":</strong> ", 
        ifelse(round_data$student2$role == "supervisor", "👔 Supervisor", "👤 Employee"), "<br>",
        ifelse(round_data$student2$role == "employee", 
               paste0("Assigned Employee Profile: <em>", round_data$student2$employee$name, 
                     " (", round_data$student2$employee$nine_box_position, ")</em>"), ""),
        "</div>"
      ))
    })
    
    # Role reversal
    observeEvent(input$reverse_roles, {
      req(values$assignments)
      values$current_round <- ifelse(values$current_round == 1, 2, 1)
      showNotification(paste("Switched to Round", values$current_round, "- Roles have been reversed!"), type = "message")
    })
    
    # Assignment confirmation
    observeEvent(input$confirm_assignments, {
      req(values$assignments)
      showNotification("Assignments confirmed! Proceed to Step 4 for role-specific guidance.", type = "message")
    })
    
    # Current round info for Step 4
    output$current_round_info <- renderUI({
      req(values$assignments, values$current_round)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      HTML(paste0(
        "<strong>Round ", values$current_round, " - Current Assignments:</strong><br>",
        "👔 <strong>Supervisor:</strong> ", 
        ifelse(round_data$student1$role == "supervisor", round_data$student1$name, round_data$student2$name), "<br>",
        "👤 <strong>Employee:</strong> ",
        ifelse(round_data$student1$role == "employee", 
               paste0(round_data$student1$name, " (playing ", round_data$student1$employee$name, ")"),
               paste0(round_data$student2$name, " (playing ", round_data$student2$employee$name, ")"))
      ))
    })
    
    # Determine if current user should see supervisor content
    output$is_supervisor <- reactive({
      req(values$assignments, values$current_round)
      # This would need additional logic to determine which student is viewing
      # For demonstration, we'll show supervisor content by default
      TRUE
    })
    outputOptions(output, "is_supervisor", suspendWhenHidden = FALSE)
    
    # Selected employee info display
    output$selected_employee_info <- renderText({
      req(input$roleplay_employee, values$employee_data)
      employee <- values$employee_data[values$employee_data$employee_id == input$roleplay_employee, ]
      paste0(employee$name, " - ", employee$department, " (Level ", employee$level, ")\n",
             "9-Box Position: ", employee$nine_box_position)
    })
    
    # Employee-specific guidance content
    output$employee_guidance_content <- renderUI({
      req(input$roleplay_employee, values$employee_data)
      employee <- values$employee_data[values$employee_data$employee_id == input$roleplay_employee, ]
      
      content <- paste0(
        "<h6>Your Performance Review Preparation</h6>",
        "<p>You are <strong>", employee$name, "</strong> from the ", employee$department, " department.</p>",
        "<p><strong>Your Role:</strong> You will be receiving feedback from your supervisor about your performance.</p>",
        "<h6>Things to Consider:</h6>",
        "<ul>",
        "<li><strong>Self-reflection:</strong> Think about your accomplishments and challenges this period</li>",
        "<li><strong>Career goals:</strong> Be ready to discuss your development interests and aspirations</li>",
        "<li><strong>Questions:</strong> Prepare questions about your role, development opportunities, or support needed</li>",
        "<li><strong>Open mindset:</strong> Be receptive to feedback and ready to discuss improvement areas</li>",
        "<li><strong>Professional demeanor:</strong> Maintain a positive, collaborative attitude throughout the discussion</li>",
        "</ul>",
        "<p><em>Note: You will not see the supervisor's specific guidance or your exact 9-box position beforehand, as this simulates a realistic performance review scenario.</em></p>"
      )
      
      HTML(content)
    })
    
    # Supervisor coaching guidance outputs
    output$supervisor_coaching_guidance <- renderUI({
      req(values$assignments, values$current_round)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      # Get the employee being reviewed
      employee <- if(round_data$student1$role == "employee") {
        round_data$student1$employee
      } else {
        round_data$student2$employee
      }
      
      # Get the appropriate guidance content
      position_key <- paste0(
        tolower(employee$performance_label), "_", 
        tolower(employee$potential_label)
      )
      
      if(position_key %in% names(guidance_content)) {
        guidance <- guidance_content[[position_key]]
        HTML(paste0("<p><strong>", guidance$title, "</strong></p><p>", guidance$content, "</p>"))
      } else {
        HTML("<p>Development guidance for this employee's 9-box position.</p>")
      }
    })
    
    output$coaching_bullet_points <- renderUI({
      req(values$assignments, values$current_round)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      # Get the employee being reviewed
      employee <- if(round_data$student1$role == "employee") {
        round_data$student1$employee
      } else {
        round_data$student2$employee
      }
      
      # Generate coaching points based on performance/potential
      points <- c()
      
      if(employee$performance_rating == 3) {
        points <- c(points, "Acknowledge their strong performance and specific achievements")
      } else if(employee$performance_rating == 2) {
        points <- c(points, "Discuss specific areas where performance can be elevated to high level")
      } else {
        points <- c(points, "Address performance gaps with clear examples and expectations")
      }
      
      if(employee$potential_rating == 3) {
        points <- c(points, "Explore advancement opportunities and leadership development")
      } else if(employee$potential_rating == 2) {
        points <- c(points, "Identify skill development areas to unlock higher potential")
      } else {
        points <- c(points, "Focus on mastering current role and building foundational skills")
      }
      
      points <- c(points, paste0("Reference specific examples from the ", input$method_selection, " assessment"))
      points <- c(points, "Set clear, measurable goals for the next review period")
      
      HTML(paste0("<ul><li>", paste(points, collapse = "</li><li>"), "</li></ul>"))
    })
    
    # Generate role-play scenario with method-specific performance data
    observeEvent(input$generate_roleplay, {
      req(input$roleplay_employee, input$user_role, values$employee_data, input$method_selection)
      
      employee <- values$employee_data[values$employee_data$employee_id == input$roleplay_employee, ]
      
      # Generate method-specific performance data based on employee's performance level
      performance_data <- generate_method_specific_data(employee, input$method_selection)
      
      values$roleplay_data <- list(
        employee = employee,
        user_role = input$user_role,
        appraisal_method = input$method_selection,
        appraiser_type = input$appraiser_selection,
        performance_data = performance_data
      )
    })
    
    # Display role-play scenario with method-specific performance data
    output$roleplay_scenario <- renderUI({
      req(values$roleplay_data)
      
      employee <- values$roleplay_data$employee
      user_role <- values$roleplay_data$user_role
      performance_data <- values$roleplay_data$performance_data
      
      # Generate performance data display based on method
      performance_html <- generate_performance_display_html(performance_data)
      
      scenario_html <- paste0(
        "<div class='role-play-section'>",
        "<h4>Role-Play Scenario</h4>",
        "<p><strong>Employee:</strong> ", employee$name, "</p>",
        "<p><strong>Department:</strong> ", employee$department, "</p>",
        "<p><strong>Level:</strong> ", employee$level, "</p>",
        "<p><strong>9-Box Position:</strong> ", employee$nine_box_position, "</p>",
        "<p><strong>Your Role:</strong> ", ifelse(user_role == "supervisor", "Supervisor", "Employee"), "</p>",
        "<hr>",
        
        # Performance Data Section
        "<div style='background: #f8f9fa; padding: 15px; border-radius: 5px; margin: 10px 0;'>",
        "<h5>📊 Performance Data for Discussion</h5>",
        performance_html,
        "</div>",
        "<hr>",
        
        if(user_role == "supervisor") {
          paste0(
            "<h5>👔 Supervisor Instructions:</h5>",
            "<p>You are conducting a performance review with ", employee$name, ". Use the performance data above and their 9-box position (", 
            employee$nine_box_position, ") to guide your discussion:</p>",
            "<ul>",
            "<li><strong>Review the specific performance data</strong> provided based on your ", 
            switch(values$roleplay_data$appraisal_method,
                   "psychological" = "Psychological Appraisals",
                   "critical_incident" = "Critical Incident Appraisals", 
                   "mbo" = "Management By Objectives (MBO)",
                   "bars" = "Behaviorally Anchored Rating Scales (BARS)"), " method</li>",
            "<li><strong>Discuss specific examples</strong> from the performance data</li>",
            "<li><strong>Connect performance to development opportunities</strong> aligned with their potential</li>",
            "<li><strong>Set goals</strong> for the next review period based on the assessment method</li>",
            "</ul>"
          )
        } else {
          paste0(
            "<h5>👤 Employee Instructions:</h5>",
            "<p>You are ", employee$name, " receiving your performance review. Review the performance data above and consider:</p>",
            "<ul>",
            "<li><strong>Your reactions</strong> to the specific performance feedback provided</li>",
            "<li><strong>Your perspective</strong> on the examples or data presented</li>",
            "<li><strong>Your career aspirations</strong> and how they align with the assessment</li>",
            "<li><strong>Support or resources</strong> you need to improve or advance</li>",
            "<li><strong>Questions</strong> about the evaluation method or results</li>",
            "</ul>"
          )
        },
        "</div>"
      )
      
      HTML(scenario_html)
    })
    
    # Session status display
    output$session_status <- renderUI({
      req(values$assignments, values$current_round)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      supervisor_name <- ifelse(round_data$student1$role == "supervisor", 
                               round_data$student1$name, round_data$student2$name)
      employee_name <- ifelse(round_data$student1$role == "employee", 
                             round_data$student1$name, round_data$student2$name)
      employee_profile <- ifelse(round_data$student1$role == "employee", 
                                round_data$student1$employee$nine_box_position, 
                                round_data$student2$employee$nine_box_position)
      
      HTML(paste0(
        "<div class='alert alert-warning'>",
        "<h5><strong>Round ", values$current_round, " - Performance Review Session</strong></h5>",
        "<div class='row'>",
        "<div class='col-md-6'>",
        "<strong>👔 Supervisor:</strong> ", supervisor_name, "<br>",
        "<strong>🎯 Appraisal Method:</strong> ", switch(input$method_selection,
          "mbo" = "Management By Objectives (MBO)",
          "critical_incident" = "Critical Incident Appraisals",
          "bars" = "Behaviorally Anchored Rating Scales (BARS)",
          "psychological" = "Psychological Appraisals"), "<br>",
        "</div>",
        "<div class='col-md-6'>",
        "<strong>👤 Employee:</strong> ", employee_name, "<br>",
        "<strong>📋 Employee Profile:</strong> ", employee_profile, "<br>",
        "</div>",
        "</div>",
        "</div>"
      ))
    })
    
    # Current user role determination
    output$current_user_is_supervisor <- reactive({
      req(values$assignments, values$current_round)
      # For demonstration, we'll alternate or use a default
      # In real implementation, this would be based on user authentication
      TRUE  # This could be dynamic based on user login
    })
    outputOptions(output, "current_user_is_supervisor", suspendWhenHidden = FALSE)
    
    # Session performance data display
    output$session_performance_data <- renderUI({
      req(values$assignments, values$current_round, input$method_selection)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      # Get the employee being reviewed
      employee <- if(round_data$student1$role == "employee") {
        round_data$student1$employee
      } else {
        round_data$student2$employee
      }
      
      # Generate method-specific performance data
      performance_data <- generate_method_specific_data(employee, input$method_selection)
      
      # Generate display HTML
      performance_html <- generate_performance_display_html(performance_data)
      
      HTML(paste0(
        "<div style='background: #f8f9fa; padding: 15px; border-radius: 5px;'>",
        "<h6><strong>", employee$name, " - Performance Data</strong></h6>",
        "<p><strong>9-Box Position:</strong> ", employee$nine_box_position, "</p>",
        performance_html,
        "</div>"
      ))
    })
    
    # Supervisor talking points
    output$supervisor_talking_points <- renderUI({
      req(values$assignments, values$current_round)
      round_data <- values$assignments[[paste0("round", values$current_round)]]
      
      # Get the employee being reviewed
      employee <- if(round_data$student1$role == "employee") {
        round_data$student1$employee
      } else {
        round_data$student2$employee
      }
      
      # Generate specific talking points
      points <- c()
      
      # Performance-based points
      if(employee$performance_rating == 3) {
        points <- c(points, paste0("✅ Acknowledge their <strong>", employee$performance_label, "</strong> performance level"))
        points <- c(points, "🎯 Discuss how to maintain excellence and take on new challenges")
      } else if(employee$performance_rating == 2) {
        points <- c(points, paste0("📈 Recognize their <strong>", employee$performance_label, "</strong> performance with room for growth"))
        points <- c(points, "🎯 Identify specific areas where they can reach high performance")
      } else {
        points <- c(points, paste0("⚠️ Address the <strong>", employee$performance_label, "</strong> performance level with concrete examples"))
        points <- c(points, "🎯 Create a clear performance improvement plan")
      }
      
      # Potential-based points
      if(employee$potential_rating == 3) {
        points <- c(points, paste0("🚀 Explore their <strong>", employee$potential_label, "</strong> potential for advancement"))
        points <- c(points, "📋 Discuss leadership development and career progression")
      } else if(employee$potential_rating == 2) {
        points <- c(points, paste0("🌱 Nurture their <strong>", employee$potential_label, "</strong> potential through targeted development"))
        points <- c(points, "📚 Identify skill gaps and training opportunities")
      } else {
        points <- c(points, paste0("🎯 Focus on maximizing contribution in their current role"))
        points <- c(points, "⚙️ Ensure they have the support needed to excel")
      }
      
      # Method-specific reminders
      method_point <- switch(input$method_selection,
        "mbo" = "📊 Reference specific goal achievement data and metrics",
        "critical_incident" = "📝 Use documented behavioral examples and incidents",
        "bars" = "⭐ Discuss specific behavioral ratings and descriptions",
        "psychological" = "🧠 Reference cognitive abilities and personality assessment results"
      )
      points <- c(points, method_point)
      
      HTML(paste0("<ul><li>", paste(points, collapse = "</li><li>"), "</li></ul>"))
    })
    
    # Session completion and role switching
    observeEvent(input$complete_session, {
      showNotification("Session completed! Great work on the performance review.", type = "message")
    })
    
    observeEvent(input$proceed_round2, {
      values$current_round <- 2
      showNotification("Switched to Round 2! Roles have been reversed. Review your new assignments above.", type = "message")
    })
    
    # Session completion summary
    output$session_completion_summary <- renderUI({
      req(input$complete_session > 0, values$current_round)
      
      if(values$current_round == 1) {
        HTML("
        <p><strong>Round 1 Complete!</strong> You've successfully completed your first performance review session.</p>
        <p>Click 'Proceed to Round 2' to experience the other perspective with role reversal.</p>
        ")
      } else {
        HTML("
        <p><strong>Both Rounds Complete!</strong> You've now experienced performance management from both supervisor and employee perspectives.</p>
        <p>Download your final report to capture the complete learning experience.</p>
        ")
      }
    })
    
    # Current method display
    output$current_method <- renderText({
      switch(input$method_selection,
        "mbo" = "MBO",
        "critical_incident" = "Critical Incident",
        "bars" = "BARS", 
        "psychological" = "Psychological Appraisals",
        "Selected Appraisal")
    })
    
    # Show round 2 button condition
    output$show_round2_button <- reactive({
      req(input$complete_session > 0, values$current_round)
      values$current_round == 1
    })
    outputOptions(output, "show_round2_button", suspendWhenHidden = FALSE)
    
    # Session materials download handler
    output$download_session_materials <- downloadHandler(
      filename = function() {
        req(values$assignments, values$current_round)
        paste0("Session_Materials_Round", values$current_round, "_", format(Sys.Date(), "%Y%m%d"), ".zip")
      },
      content = function(file) {
        req(values$assignments, values$current_round, input$appraiser_selection, input$method_selection)
        
        # Create temporary directory for files
        temp_dir <- tempdir()
        
        # Generate supervisor report
        round_data <- values$assignments[[paste0("round", values$current_round)]]
        employee <- if(round_data$student1$role == "employee") {
          round_data$student1$employee
        } else {
          round_data$student2$employee
        }
        performance_data <- generate_method_specific_data(employee, input$method_selection)
        outcome <- get_appraisal_outcome(input$appraiser_selection, input$method_selection)
        supervisor_content <- generate_performance_report_content(employee, performance_data, 
                                                                 input$appraiser_selection, input$method_selection, outcome)
        supervisor_rmd <- file.path(temp_dir, "Supervisor_Report.Rmd")
        writeLines(supervisor_content, supervisor_rmd)
        supervisor_pdf <- file.path(temp_dir, "Supervisor_Report.pdf")
        rmarkdown::render(supervisor_rmd, output_file = supervisor_pdf, quiet = TRUE)
        
        # Generate employee report
        employee_content <- generate_employee_report_content(values$assignments, values$current_round, 
                                                            input$appraiser_selection, input$method_selection)
        employee_rmd <- file.path(temp_dir, "Employee_Report.Rmd")
        writeLines(employee_content, employee_rmd)
        employee_pdf <- file.path(temp_dir, "Employee_Report.pdf")
        rmarkdown::render(employee_rmd, output_file = employee_pdf, quiet = TRUE)
        
        # Create zip file
        if(requireNamespace("zip", quietly = TRUE)) {
          zip::zip(file, files = c(supervisor_pdf, employee_pdf), 
                  mode = "cherry-pick", root = temp_dir)
        } else {
          # Fallback: just copy one file if zip not available
          file.copy(supervisor_pdf, file)
        }
      }
    )
    
    # Session report download handler
    output$download_session_report <- downloadHandler(
      filename = function() {
        req(values$assignments, values$current_round)
        paste0("Session_Report_Round", values$current_round, "_", format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        req(values$assignments, values$current_round, input$appraiser_selection, input$method_selection)
        
        # Generate session summary report
        report_content <- generate_session_report_content(values$assignments, values$current_round, 
                                                         input$appraiser_selection, input$method_selection,
                                                         input$review_summary, input$development_commitments,
                                                         input$learning_insights, input$method_effectiveness)
        
        # Create temporary Rmd file
        temp_rmd <- tempfile(fileext = ".Rmd")
        writeLines(report_content, temp_rmd)
        
        # Render to PDF
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      }
    )
    
    # Final report download handler
    output$download_final_report <- downloadHandler(
      filename = function() {
        req(values$assignments)
        paste0("Final_Performance_Management_Report_", format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        req(values$assignments, input$appraiser_selection, input$method_selection)
        
        # Generate comprehensive final report
        final_content <- generate_final_report_content(values$assignments, input$appraiser_selection, 
                                                      input$method_selection, input$review_summary,
                                                      input$development_commitments, input$learning_insights,
                                                      input$method_effectiveness, input$improvement_areas)
        
        # Create temporary Rmd file
        temp_rmd <- tempfile(fileext = ".Rmd")
        writeLines(final_content, temp_rmd)
        
        # Render to PDF
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      }
    )
    
    # Save meeting documentation (legacy - keep for compatibility)
    observeEvent(input$save_documentation, {
      showNotification("Session documentation saved successfully!", type = "message")
    })
    
    # Employee report download handler (confidential - supervisor should not read)
    output$download_employee_report <- downloadHandler(
      filename = function() {
        req(values$assignments, values$current_round)
        round_data <- values$assignments[[paste0("round", values$current_round)]]
        
        # Get the employee being reviewed
        employee <- if(round_data$student1$role == "employee") {
          round_data$student1$employee
        } else {
          round_data$student2$employee
        }
        
        paste0("Employee_Report_", gsub(" ", "_", employee$name), "_", 
               format(Sys.Date(), "%Y%m%d"), ".pdf")
      },
      content = function(file) {
        req(values$assignments, values$current_round, input$appraiser_selection, input$method_selection)
        
        # Generate the employee report content
        rmd_content <- generate_employee_report_content(values$assignments, values$current_round, 
                                                       input$appraiser_selection, input$method_selection)
        
        # Create temporary Rmd file
        temp_rmd <- tempfile(fileext = ".Rmd")
        writeLines(rmd_content, temp_rmd)
        
        # Render to PDF
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      }
    )
    
    # Performance report download handler for supervisors
    output$download_performance_report <- downloadHandler(
      filename = function() {
        req(values$assignments, values$current_round)
        round_data <- values$assignments[[paste0("round", values$current_round)]]
        
        # Get the employee being reviewed (subordinate's assigned employee)
        employee <- if(round_data$student1$role == "employee") {
          round_data$student1$employee
        } else {
          round_data$student2$employee
        }
        
        paste0("performance_report_", gsub(" ", "_", employee$name), "_", Sys.Date(), ".pdf")
      },
      content = function(file) {
        req(values$assignments, values$current_round, input$method_selection)
        
        round_data <- values$assignments[[paste0("round", values$current_round)]]
        
        # Get the employee being reviewed
        employee <- if(round_data$student1$role == "employee") {
          round_data$student1$employee
        } else {
          round_data$student2$employee
        }
        
        # Generate method-specific performance data
        performance_data <- generate_method_specific_data(employee, input$method_selection)
        
        # Create temporary Rmd file
        temp_rmd <- tempfile(fileext = ".Rmd")
        
        # Generate PDF content for performance report
        rmd_content <- generate_performance_report_content(employee, performance_data, 
                                                          input$appraiser_selection, 
                                                          input$method_selection,
                                                          values$appraisal_outcome)
        
        writeLines(rmd_content, temp_rmd)
        
        # Render to PDF
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      }
    )
    
    # Role-play PDF download handler
    output$download_roleplay_pdf <- downloadHandler(
      filename = function() {
        paste0("roleplay_handout_", Sys.Date(), ".pdf")
      },
      content = function(file) {
        # Create temporary Rmd file
        temp_rmd <- tempfile(fileext = ".Rmd")
        
        # Generate PDF content
        rmd_content <- generate_roleplay_pdf_content(values$roleplay_data, 
                                                    input$appraiser_selection, 
                                                    input$method_selection,
                                                    values$appraisal_outcome)
        
        writeLines(rmd_content, temp_rmd)
        
        # Render to PDF
        rmarkdown::render(temp_rmd, output_file = file, quiet = TRUE)
      }
    )
  })
}

# Helper function to generate PDF content with performance data
generate_roleplay_pdf_content <- function(roleplay_data, appraiser, method, outcome) {
  
  employee <- roleplay_data$employee
  performance_data <- roleplay_data$performance_data
  
  appraiser_labels <- list(
    "supervisor" = "Supervisor",
    "supervisor_subordinates" = "Supervisor and subordinates",
    "supervisor_self" = "Supervisor and self", 
    "supervisor_subordinates_self" = "Supervisor, subordinates, and self"
  )
  
  method_labels <- list(
    "psychological" = "Psychological Appraisals",
    "critical_incident" = "Critical Incident Appraisals",
    "mbo" = "Management By Objectives (MBO)",
    "bars" = "Behaviorally Anchored Rating Scales (BARS)"
  )
  
  content <- paste0('
---
title: "Performance Management Role-Play Handout"
date: "', Sys.Date(), '"
output: pdf_document
geometry: margin=1in
---

# Performance Appraisal System Context

## Your Selections
- **Appraiser:** ', appraiser_labels[[appraiser]], '
- **Method:** ', method_labels[[method]], '

## Selection Outcome
', outcome, '

---

# Employee Profile for Role-Play

## Basic Information
- **Name:** ', employee$name, '
- **Department:** ', employee$department, '
- **Level:** ', employee$level, '
- **Tenure:** ', employee$tenure_years, ' years
- **Salary:** $', format(employee$salary, big.mark = ","), '

## Performance Data
- **Current Performance:** ', employee$performance_label, '
- **Potential Rating:** ', employee$potential_label, '
- **9-Box Position:** ', employee$nine_box_position, '

---

# Performance Data for Discussion

', generate_performance_pdf_content(performance_data), '

---

# Role-Play Instructions

## Scenario Context
This performance discussion should incorporate your selected appraisal method (', method_labels[[method]], ') and involve the designated appraisers (', appraiser_labels[[appraiser]], ').

## Discussion Focus Areas

### For Supervisors:
1. Review current performance relative to expectations
2. Discuss development opportunities based on potential rating
3. Set goals aligned with 9-box position
4. Address career progression possibilities

### For Employees:
1. Self-reflection on performance and achievements
2. Express career aspirations and development interests  
3. Discuss challenges and support needs
4. Commit to future development actions

---

# Meeting Documentation Template

## Key Discussion Points
_Space for notes on main topics covered_



## Employee Commitments
_What did the employee agree to work on?_



## Supervisor Follow-up Actions
_What will the supervisor do to support development?_



## Next Review Timeline
_When will progress be reviewed?_



---

*This handout was generated by the HRIS Performance Management System*
')

  return(content)
}

# Helper function to generate performance data content for PDF
generate_performance_pdf_content <- function(performance_data) {
  if (is.null(performance_data)) return("")
  
  if (performance_data$type == "MBO") {
    content <- paste0("## Management By Objectives Assessment\n\n",
                     "**", performance_data$summary, "**\n\n",
                     "### Goal Achievement Details:\n\n")
    
    for (goal in names(performance_data$goals_detail)) {
      result <- performance_data$goals_detail[[goal]]
      content <- paste0(content, "- **", goal, ":** ", result, "\n")
    }
    
  } else if (performance_data$type == "Critical Incident") {
    content <- paste0("## Critical Incident Assessment\n\n",
                     "**", performance_data$summary, "**\n\n",
                     "### Positive Incidents:\n\n")
    
    for (incident in performance_data$positive_incidents) {
      content <- paste0(content, "- ", incident, "\n")
    }
    
    content <- paste0(content, "\n### Areas for Improvement:\n\n")
    for (incident in performance_data$negative_incidents) {
      content <- paste0(content, "- ", incident, "\n")
    }
    
  } else if (performance_data$type == "BARS") {
    content <- paste0("## Behaviorally Anchored Rating Scales\n\n",
                     "**", performance_data$summary, "**\n\n",
                     "### Behavioral Ratings:\n\n")
    
    for (behavior in names(performance_data$behavioral_ratings)) {
      rating_info <- performance_data$behavioral_ratings[[behavior]]
      content <- paste0(content, "- **", behavior, ":** ", rating_info$rating, "/5.0  \n  ",
                       "_", rating_info$description, "_\n\n")
    }
    
  } else if (performance_data$type == "Psychological Assessment") {
    content <- paste0("## Psychological Assessment\n\n",
                     "**", performance_data$summary, "**\n\n",
                     "### Assessment Results:\n\n")
    
    for (aspect in names(performance_data$psychological_profile)) {
      assessment <- performance_data$psychological_profile[[aspect]]
      display_name <- switch(aspect,
        "cognitive_ability" = "Cognitive Ability",
        "personality_traits" = "Personality Traits", 
        "leadership_potential" = "Leadership Potential",
        "motivation" = "Motivation Factors",
        "stress_management" = "Stress Management"
      )
      
      content <- paste0(content, "- **", display_name, ":** ", assessment, "\n\n")
    }
  }
  
  return(content)
}

# Helper function to generate employee data for the 9-box matrix
generate_employee_data <- function() {
  # Set seed for reproducible results
  set.seed(123)
  
  # Define departments and names
  departments <- c("Sales", "Marketing", "Operations", "Finance", "HR", "IT", "Legal", "Engineering")
  first_names <- c("John", "Sarah", "Michael", "Jessica", "David", "Emily", "Christopher", "Ashley", 
                   "Matthew", "Amanda", "Joshua", "Stephanie", "Andrew", "Jennifer", "Daniel", "Elizabeth",
                   "Anthony", "Melissa", "Mark", "Michelle", "Steven", "Nicole", "Kenneth", "Amy",
                   "Paul", "Angela", "Joshua", "Brenda", "Kevin", "Emma", "Brian", "Olivia")
  last_names <- c("Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis",
                  "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Wilson", "Anderson", "Thomas",
                  "Taylor", "Moore", "Jackson", "Martin", "Lee", "Perez", "Thompson", "White")
  
  # Generate 50 employees
  n_employees <- 50
  
  employees <- data.frame(
    name = paste(sample(first_names, n_employees, replace = TRUE), 
                sample(last_names, n_employees, replace = TRUE)),
    department = sample(departments, n_employees, replace = TRUE),
    level = sample(1:5, n_employees, replace = TRUE, prob = c(0.3, 0.25, 0.25, 0.15, 0.05)),
    tenure_years = round(runif(n_employees, 0.5, 15), 1),
    salary = round(runif(n_employees, 45000, 150000), -3),
    stringsAsFactors = FALSE
  )
  
  # Assign performance and potential ratings (1-3 scale)
  employees$performance_rating <- sample(1:3, n_employees, replace = TRUE, prob = c(0.2, 0.6, 0.2))
  employees$potential_rating <- sample(1:3, n_employees, replace = TRUE, prob = c(0.25, 0.5, 0.25))
  
  # Create labels
  employees$performance_label <- case_when(
    employees$performance_rating == 1 ~ "Low",
    employees$performance_rating == 2 ~ "Moderate", 
    employees$performance_rating == 3 ~ "High",
    TRUE ~ "Unknown"
  )
  
  employees$potential_label <- case_when(
    employees$potential_rating == 1 ~ "Low",
    employees$potential_rating == 2 ~ "Moderate",
    employees$potential_rating == 3 ~ "High", 
    TRUE ~ "Unknown"
  )
  
  # Create 9-box position labels
  employees$nine_box_position <- case_when(
    employees$performance_rating == 3 & employees$potential_rating == 3 ~ "Star",
    employees$performance_rating == 3 & employees$potential_rating == 2 ~ "High Performer", 
    employees$performance_rating == 3 & employees$potential_rating == 1 ~ "Key Player",
    employees$performance_rating == 2 & employees$potential_rating == 3 ~ "High Potential",
    employees$performance_rating == 2 & employees$potential_rating == 2 ~ "Core Player",
    employees$performance_rating == 2 & employees$potential_rating == 1 ~ "Solid Performer",
    employees$performance_rating == 1 & employees$potential_rating == 3 ~ "Potential Gem",
    employees$performance_rating == 1 & employees$potential_rating == 2 ~ "Inconsistent Player",
    employees$performance_rating == 1 & employees$potential_rating == 1 ~ "Risk",
    TRUE ~ "Unclassified"
  )
  
  return(employees)
}

# Helper function to get appraisal outcome based on selections
get_appraisal_outcome <- function(appraiser, method) {
  # Define outcomes based on the performance appraisal incident
  if (appraiser == "supervisor") {
    if (method %in% c("psychological", "critical_incident")) {
      return("The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.")
    } else if (method %in% c("mbo", "bars")) {
      return("The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.")
    }
  } else if (appraiser == "supervisor_subordinates") {
    return("Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.")
  } else if (appraiser == "supervisor_self") {
    if (method %in% c("psychological", "critical_incident")) {
      return("The appraisal system you chose is a good one for an organization like yours that has limited experience doing appraisals.")
    } else if (method %in% c("mbo", "bars")) {
      return("The appraisal system you chose, although very good, can be challenging for an organization without previous experience in appraisals. It may take some time to implement effectively.")
    }
  } else if (appraiser == "supervisor_subordinates_self") {
    return("Your appraisal system selection is good, but supervisors are unhappy that your recommendation allows subordinates to evaluate them.")
  }
  
  return("The selected appraisal combination provides a comprehensive approach to performance evaluation.")
}

# Helper function to generate employee report content (confidential - supervisors should not read)
generate_employee_report_content <- function(assignments, current_round, appraiser, method) {
  round_data <- assignments[[paste0("round", current_round)]]
  
  # Get the employee being reviewed
  employee <- if(round_data$student1$role == "employee") {
    round_data$student1$employee
  } else {
    round_data$student2$employee
  }
  
  # Get supervisor and employee names
  supervisor_name <- ifelse(round_data$student1$role == "supervisor", 
                           round_data$student1$name, round_data$student2$name)
  employee_name <- ifelse(round_data$student1$role == "employee", 
                         round_data$student1$name, round_data$student2$name)
  
  # Generate method-specific performance data (same as supervisor report)
  performance_data <- generate_method_specific_data(employee, method)
  performance_content <- generate_performance_pdf_content(performance_data)
  
  # Get appraisal outcome
  outcome <- get_appraisal_outcome(appraiser, method)
  
  # Get method display names
  appraiser_display <- switch(appraiser,
    "supervisor" = "Supervisor",
    "supervisor_subordinates" = "Supervisor and Subordinates", 
    "supervisor_self" = "Supervisor and Self",
    "supervisor_subordinates_self" = "Supervisor, Subordinates, and Self"
  )
  
  method_display <- switch(method,
    "mbo" = "Management By Objectives (MBO)",
    "critical_incident" = "Critical Incident Appraisals",
    "bars" = "Behaviorally Anchored Rating Scales (BARS)",
    "psychological" = "Psychological Appraisals"
  )
  
  # Create Rmarkdown content with employee assessment guidance
  content <- paste0('
---
title: "Performance Review - Employee Assessment Guide"
subtitle: "Role-Play Exercise Materials"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    latex_engine: xelatex
---

\\begin{center}
\\Large\\textbf{🚨 CONFIDENTIAL EMPLOYEE MATERIALS 🚨}\\\\
\\large\\textbf{For Employee Role Only - Do Not Share with Supervisor}
\\end{center}

---

## 👤 Your Role-Play Assignment

**Your Role**: Employee (Subordinate)  
**Your Name**: ', employee_name, '  
**Supervisor**: ', supervisor_name, '  
**Employee Profile**: ', employee$name, ' (', employee$nine_box_position, ')

---

## 📋 Performance Data for Discussion

*Note: This is the same performance data your supervisor has, ensuring consistency.*

**Employee**: ', employee$name, '  
**Position**: ', employee$department, ' Department  
**Performance Level**: ', employee$performance_label, ' Performance  
**Potential Level**: ', employee$potential_label, ' Potential  
**9-Box Classification**: ', employee$nine_box_position, '

### ', method_display, ' Assessment Results

', performance_content, '

---

## 🎯 Your Assessment Mission

**CRITICAL**: Your supervisor does not know you have these assessment criteria. Use them to evaluate the quality of feedback you receive.

### 📊 Supervisor Feedback Quality Scorecard

Rate your supervisor on each of these behaviors during the performance review:

#### 1. **Use of Specific Examples** (Excellent/Good/Needs Improvement)
- Did they reference specific data points from the performance report?
- Did they provide concrete examples rather than general statements?
- Did they connect feedback to actual work situations?

#### 2. **Active Listening Demonstration** (Excellent/Good/Needs Improvement)
- Did they ask for your perspective and input?
- Did they paraphrase or summarize what you said?
- Did they appear engaged and focused during your responses?

#### 3. **Balanced Feedback Approach** (Excellent/Good/Needs Improvement)
- Did they acknowledge your strengths and achievements?
- Did they address development areas constructively?
- Was the feedback balanced rather than overly critical or praise-heavy?

#### 4. **Seeking Employee Input** (Excellent/Good/Needs Improvement)
- Did they ask open-ended questions about your experience?
- Did they invite you to share your perspective on performance challenges?
- Did they seek your input on development goals and support needs?

#### 5. **Goal Setting and Next Steps** (Excellent/Good/Needs Improvement)
- Did they work with you to establish clear, actionable development goals?
- Did they discuss specific support they will provide?
- Did they set clear expectations for follow-up and check-ins?

---

## 🎭 Your Role-Play Preparation

### As the Employee, You Should:

1. **Be Prepared to Discuss**:
   - Your perspective on the performance data shown above
   - Challenges you faced during the review period
   - Your career goals and development interests
   - Support you need from your supervisor

2. **Actively Participate**:
   - Ask clarifying questions about feedback
   - Share your thoughts on performance assessments
   - Engage in goal-setting discussions
   - Request specific support for development

3. **Observe Supervisor Behaviors**:
   - Note how they reference the performance data
   - Assess their listening skills and engagement
   - Evaluate the balance and constructiveness of feedback
   - Judge the quality of goal-setting discussion

### Key Behavioral Indicators to Watch For:

**Excellent Supervisor Behaviors**:
- References specific metrics and examples from your performance data
- Asks "What is your perspective on..." or "How did you experience..."
- Acknowledges your achievements before discussing development areas
- Collaborates with you on setting development goals
- Shows genuine interest in supporting your growth

**Behaviors Needing Improvement**:
- Vague feedback without specific examples
- Dominates conversation without seeking your input
- Focuses only on problems without recognizing strengths
- Sets goals unilaterally without your input
- Appears disinterested or distracted

---

## 📝 Assessment Documentation

During the role-play, mentally note examples for each category. After the session, you will document:

1. **Specific examples** of supervisor feedback behaviors
2. **Quality ratings** for each assessment category
3. **Overall effectiveness** of the performance discussion
4. **Suggestions for improvement** in supervisor feedback approach

---

## 🔄 Role Reversal Preparation

After completing this round, you will switch roles and become the supervisor. This experience of being assessed will help you understand what effective feedback feels like from the employee perspective.

---

**Remember**: Your supervisor should not read this document as it contains the assessment criteria you will be using to evaluate their performance management skills.
')
  
  return(content)
}

# Helper function to generate session report content
generate_session_report_content <- function(assignments, current_round, appraiser, method, 
                                           review_summary = "", development_commitments = "",
                                           learning_insights = "", method_effectiveness = "") {
  round_data <- assignments[[paste0("round", current_round)]]
  
  # Get employee and names
  employee <- if(round_data$student1$role == "employee") {
    round_data$student1$employee
  } else {
    round_data$student2$employee
  }
  
  supervisor_name <- ifelse(round_data$student1$role == "supervisor", 
                           round_data$student1$name, round_data$student2$name)
  employee_name <- ifelse(round_data$student1$role == "employee", 
                         round_data$student1$name, round_data$student2$name)
  
  method_display <- switch(method,
    "mbo" = "Management By Objectives (MBO)",
    "critical_incident" = "Critical Incident Appraisals",
    "bars" = "Behaviorally Anchored Rating Scales (BARS)",
    "psychological" = "Psychological Appraisals"
  )
  
  content <- paste0('
---
title: "Performance Review Session Report"
subtitle: "Round ', current_round, ' Learning Documentation"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    latex_engine: xelatex
---

## Session Overview

**Round**: ', current_round, ' of 2  
**Supervisor**: ', supervisor_name, '  
**Employee**: ', employee_name, '  
**Employee Profile**: ', employee$name, ' (', employee$nine_box_position, ')  
**Appraisal Method**: ', method_display, '

---

## Performance Review Outcomes

### Key Discussion Points Covered
', ifelse(review_summary != "", review_summary, "No summary provided"), '

### Employee Development Commitments  
', ifelse(development_commitments != "", development_commitments, "No commitments documented"), '

---

## Learning Assessment

### Key Learning Insights
', ifelse(learning_insights != "", learning_insights, "No insights documented"), '

### Method Effectiveness Assessment
', ifelse(method_effectiveness != "", method_effectiveness, "No assessment provided"), '

---

## Session Completion

This session was completed on ', format(Sys.Date(), "%B %d, %Y"), ' as part of the Performance Management Role-Play Exercise.

', ifelse(current_round == 1, '**Next Step**: Proceed to Round 2 with role reversal for complete learning experience.', '**Learning Complete**: Both supervisor and employee perspectives have been experienced.'), '
')
  
  return(content)
}

# Helper function to generate final report content
generate_final_report_content <- function(assignments, appraiser, method, 
                                         review_summary = "", development_commitments = "",
                                         learning_insights = "", method_effectiveness = "",
                                         improvement_areas = "") {
  
  method_display <- switch(method,
    "mbo" = "Management By Objectives (MBO)",
    "critical_incident" = "Critical Incident Appraisals", 
    "bars" = "Behaviorally Anchored Rating Scales (BARS)",
    "psychological" = "Psychological Appraisals"
  )
  
  appraiser_display <- switch(appraiser,
    "supervisor" = "Supervisor",
    "supervisor_subordinates" = "Supervisor and Subordinates",
    "supervisor_self" = "Supervisor and Self", 
    "supervisor_subordinates_self" = "Supervisor, Subordinates, and Self"
  )
  
  # Get data from both rounds if available
  round1_data <- assignments[["round1"]]
  round2_data <- assignments[["round2"]]
  
  content <- paste0('
---
title: "Performance Management Learning Report"
subtitle: "Complete Role-Play Exercise Documentation"
date: "', format(Sys.Date(), "%B %d, %Y"), '"
output: 
  pdf_document:
    latex_engine: xelatex
---

## Executive Summary

This report documents the complete Performance Management Role-Play Exercise, including both supervisor and employee perspectives through role reversal learning.

**Appraisal System**: ', appraiser_display, ' using ', method_display, '

---

## Round 1 Summary

**Supervisor**: ', ifelse(!is.null(round1_data), 
  ifelse(round1_data$student1$role == "supervisor", round1_data$student1$name, round1_data$student2$name), 
  "Not recorded"), '  
**Employee**: ', ifelse(!is.null(round1_data), 
  ifelse(round1_data$student1$role == "employee", round1_data$student1$name, round1_data$student2$name), 
  "Not recorded"), '  
**Employee Profile**: ', ifelse(!is.null(round1_data), 
  ifelse(round1_data$student1$role == "employee", 
         paste0(round1_data$student1$employee$name, " (", round1_data$student1$employee$nine_box_position, ")"),
         paste0(round1_data$student2$employee$name, " (", round1_data$student2$employee$nine_box_position, ")")), 
  "Not recorded"), '

', ifelse(!is.null(round2_data), 
  paste0('## Round 2 Summary (Role Reversal)

**Supervisor**: ', ifelse(round2_data$student1$role == "supervisor", round2_data$student1$name, round2_data$student2$name), '  
**Employee**: ', ifelse(round2_data$student1$role == "employee", round2_data$student1$name, round2_data$student2$name), '  
**Employee Profile**: ', ifelse(round2_data$student1$role == "employee", 
         paste0(round2_data$student1$employee$name, " (", round2_data$student1$employee$nine_box_position, ")"),
         paste0(round2_data$student2$employee$name, " (", round2_data$student2$employee$nine_box_position, ")"))), 
  ''), '

---

## Learning Outcomes

### Performance Review Skills Developed
', ifelse(review_summary != "", review_summary, "No summary provided"), '

### Development Planning Experience  
', ifelse(development_commitments != "", development_commitments, "No commitments documented"), '

### Overall Learning Insights
', ifelse(learning_insights != "", learning_insights, "No insights documented"), '

### Appraisal Method Assessment
', ifelse(method_effectiveness != "", method_effectiveness, "No assessment provided"), '

### Areas for Future Improvement
', ifelse(improvement_areas != "", improvement_areas, "No improvement areas identified"), '

---

## Educational Value Summary

This Performance Management Role-Play Exercise provided experiential learning in:

- **Performance Review Delivery**: Practicing supervisor skills in providing effective feedback
- **Feedback Reception**: Learning to receive and assess feedback quality from employee perspective  
- **Multiple Perspectives**: Understanding both sides of performance management conversations
- **Professional Assessment**: Evaluating feedback quality using evidence-based criteria
- **Method Application**: Practical experience with ', method_display, ' approach

**Completion Date**: ', format(Sys.Date(), "%B %d, %Y"), '  
**Exercise Status**: Complete - Both rounds finished with role reversal learning
')
  
  return(content)
}

# Helper function to generate performance report content for supervisors
generate_performance_report_content <- function(employee, performance_data, appraiser, method, outcome) {
  
  appraiser_labels <- list(
    "supervisor" = "Supervisor",
    "supervisor_subordinates" = "Supervisor and subordinates",
    "supervisor_self" = "Supervisor and self", 
    "supervisor_subordinates_self" = "Supervisor, subordinates, and self"
  )
  
  method_labels <- list(
    "psychological" = "Psychological Appraisals",
    "critical_incident" = "Critical Incident Appraisals",
    "mbo" = "Management By Objectives (MBO)",
    "bars" = "Behaviorally Anchored Rating Scales (BARS)"
  )
  
  content <- paste0('
---
title: "CONFIDENTIAL - Performance Report"
subtitle: "For Supervisor Use Only"
date: "', Sys.Date(), '"
output: pdf_document
geometry: margin=1in
---

\\textcolor{red}{\\textbf{CONFIDENTIAL - SUPERVISOR MATERIALS ONLY}}

---

# Performance Appraisal System Context

## Your Selected Approach
- **Appraiser:** ', appraiser_labels[[appraiser]], '
- **Method:** ', method_labels[[method]], '

## Implementation Outcome
', outcome, '

---

# Employee Information

## Basic Profile
- **Name:** ', employee$name, '
- **Department:** ', employee$department, '
- **Level:** ', employee$level, '
- **Tenure:** ', employee$tenure_years, ' years
- **Salary:** $', format(employee$salary, big.mark = ","), '

## Performance Summary
- **Current Performance Rating:** ', employee$performance_label, '
- **Potential Rating:** ', employee$potential_label, '
- **9-Box Position:** ', employee$nine_box_position, '

---

# Detailed Performance Assessment

', generate_performance_pdf_content(performance_data), '

---

# Supervisor Coaching Guidelines

## 9-Box Development Strategy

Based on this employee position, focus your discussion on appropriate development strategies.

### Discussion Framework:
1. **Review Performance Data:** Use the specific examples and metrics provided above
2. **Acknowledge Strengths:** Highlight positive performance indicators
3. **Address Development Areas:** Discuss improvement opportunities with specific examples
4. **Set Goals:** Establish clear, measurable objectives for the next period
5. **Create Development Plan:** Outline specific actions and support needed

### Coaching Tips:
- Use the performance data as evidence for your feedback
- Ask open-ended questions to encourage employee reflection
- Listen actively to the employee perspective
- Focus on behaviors and outcomes, not personality
- End with clear next steps and follow-up plans

---

# Meeting Preparation Checklist

- [ ] Review all performance data thoroughly
- [ ] Prepare specific examples from the assessment
- [ ] Plan your key messages and development recommendations
- [ ] Prepare questions to encourage employee engagement
- [ ] Schedule appropriate time and private space for discussion

---

\\textcolor{red}{\\textbf{REMINDER: This report contains confidential performance information. Do not share with the employee or other unauthorized persons.}}

*Generated by the HRIS Performance Management System*
')

  return(content)
}
