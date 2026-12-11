library(shiny)
library(wavesurfer)

# Shiny app which shows the waveform of an .opus file and allows to listen to it.
# The decoding of the .opus file is done by the browser (Chrome, Firefox, Edge and Safari >= 15 support Opus).
#   shiny::runApp(system.file("app", "opus.R", package = "wavesurfer"))

# folder where the uploaded audio files are put such that the browser can fetch them
audio_folder <- file.path(tempdir(), "opus_app")
dir.create(audio_folder, showWarnings = FALSE, recursive = TRUE)
shiny::addResourcePath("opus", audio_folder)

ui <- fluidPage(
  titlePanel("Opus player"),
  fileInput("file", "Choose an .opus file", accept = c(".opus", "audio/opus", "audio/ogg"), width = "100%"),
  textOutput("info"),
  tags$br(),
  wavesurferOutput("my_ws"),
  tags$br(),
  actionButton("play", "", icon = icon("play")),
  actionButton("pause", "", icon = icon("pause")),
  actionButton("stop", "", icon = icon("stop")),
  actionButton("skip_backward", "", icon = icon("backward")),
  actionButton("skip_forward", "", icon = icon("forward")),
  actionButton("mute", "", icon = icon("volume-off")),
  tags$p(tags$small("Tip: the space bar toggles play/pause, click on the waveform to seek."))
)

server <- function(input, output, session) {

  audio <- reactive({
    req(input$file)
    # use a unique name for each upload such that the browser does not use a cached version
    filename <- paste0(as.integer(Sys.time()), "-", basename(tempfile()), ".opus")
    file.copy(input$file$datapath, file.path(audio_folder, filename), overwrite = TRUE)
    paste0("opus/", filename)
  })

  output$info <- renderText({
    req(input$file)
    sprintf("%s (%.1f kB)", input$file$name, input$file$size / 1024)
  })

  output$my_ws <- renderWavesurfer({
    wavesurfer(audio(), waveColor = "#F8766D", progressColor = "#00BFC4") %>%
      ws_timeline() %>%
      ws_cursor()
  })

  observeEvent(input$play, ws_play("my_ws"))
  observeEvent(input$pause, ws_pause("my_ws"))
  observeEvent(input$stop, ws_stop("my_ws"))
  observeEvent(input$mute, ws_toggle_mute("my_ws"))
  observeEvent(input$skip_forward, ws_skip_forward("my_ws", 3))
  observeEvent(input$skip_backward, ws_skip_backward("my_ws", 3))
}

shinyApp(ui = ui, server = server)
