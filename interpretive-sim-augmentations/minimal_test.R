library(shiny)

ui <- fluidPage(
  titlePanel("Minimal Test App"),
  mainPanel(
    h3("Hello World!"),
    p("If you can see this, Shiny is working correctly.")
  )
)

server <- function(input, output) {
  # Empty server function
}

shinyApp(ui = ui, server = server) 