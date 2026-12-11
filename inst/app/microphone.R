library(shiny)
library(wavesurfer)

# Define UI for application that draws a histogram
ui <- fluidPage(

  # Application title
  titlePanel("Microphone"),

  actionButton("microphone", "Microphone", icon = icon("mic")),
  wavesurferOutput("my_ws", height = "100%"),

  # actionButton("play", "Play", icon = icon("play")),
  # actionButton("pause", "Pause", icon = icon("pause")),
  # actionButton("mute", "Mute", icon = icon("times")),
  # actionButton("stop", "Stop", icon = icon("stop")),
  actionButton("microphone_start", "Record", icon = icon("microphone")),
  actionButton("microphone_stop", "Stop", icon = icon("microphone-slash")),
  tags$br(),
  tags$h4("Recording"),
  verbatimTextOutput("recording"),
  uiOutput("recording_player"),
  verbatimTextOutput("input_data")
)

# Define server logic required to draw a histogram
server <- function(input, output, session) {

  output$my_ws <- renderWavesurfer({
    wavesurfer(
      waveColor = 'black',
      interact = FALSE
    )
  })

  observeEvent(input$play, {
    ws_play("my_ws")
  })

  observeEvent(input$pause, {
    ws_pause("my_ws")
  })

  observeEvent(input$mute, {
    ws_toggle_mute("my_ws")
  })

  observeEvent(input$stop, {
    ws_stop("my_ws")
  })

  observeEvent(input$microphone, {
    ws_microphone("my_ws")
  })

  observeEvent(input$microphone_stop, {
    ws_microphone_stop("my_ws")
  })

  observeEvent(input$microphone_start, {
    ws_microphone_start("my_ws")
  })

  # the recorded audio, available after ws_microphone_stop
  output$recording <- renderPrint({
    req(input$my_ws_microphone)
    str(input$my_ws_microphone)
  })

  output$recording_player <- renderUI({
    rec <- req(input$my_ws_microphone)
    tags$audio(controls = NA, src = sprintf("data:%s;base64,%s", rec$type,
               jsonlite::base64_enc(readBin(rec$datapath, "raw", file.size(rec$datapath)))))
  })

  output$input_data <- renderPrint({
    reactiveValuesToList(input)
  })
}

# Run the application
shinyApp(ui = ui, server = server)



