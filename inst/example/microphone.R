library(shiny)
library(wavesurfer)

# Visualize the sound of the microphone (the browser asks permission to use it).
ui <- fluidPage(
  titlePanel("Microphone"),
  wavesurferOutput("my_ws"),
  tags$br(),
  actionButton("microphone_start", "Start microphone", icon = icon("microphone")),
  actionButton("microphone_stop", "Stop microphone", icon = icon("stop"))
)

server <- function(input, output, session) {

  output$my_ws <- renderWavesurfer({
    wavesurfer(waveColor = "#4d6fa8", interact = FALSE) %>%
      ws_microphone(parameters = list(scrollingWaveform = TRUE))
  })

  observeEvent(input$microphone_start, ws_microphone_start("my_ws"))
  observeEvent(input$microphone_stop, ws_microphone_stop("my_ws"))
}

shinyApp(ui = ui, server = server)
