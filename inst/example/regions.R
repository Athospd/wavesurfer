library(shiny)
library(wavesurfer)

# the audio files which are shipped with the package
wav_folder <- system.file("wav", package = "wavesurfer")
shiny::addResourcePath("wav", wav_folder)

# some regions to start with
initial_regions <- data.frame(
  audio_id = NA_character_,
  region_id = c("r1", "r2"),
  start = c(1, 4),
  end = c(2.5, 5),
  label = c("first region", "second region")
)

ui <- fluidPage(
  titlePanel("wavesurfer: regions"),
  fluidRow(
    column(
      width = 8,
      selectInput("audio", "Audio", choices = list.files(wav_folder, pattern = "\\.wav$"), width = "100%")
    ),
    column(
      width = 4,
      checkboxGroupInput(
        "plugins", "Plugins", inline = TRUE,
        choices = c("timeline", "spectrogram", "minimap", "cursor"),
        selected = c("timeline", "cursor")
      )
    )
  ),
  wavesurferOutput("my_ws"),
  tags$br(),
  actionButton("play", "", icon = icon("play")),
  actionButton("pause", "", icon = icon("pause")),
  actionButton("stop", "", icon = icon("stop")),
  actionButton("skip_backward", "", icon = icon("backward")),
  actionButton("skip_forward", "", icon = icon("forward")),
  actionButton("mute", "", icon = icon("volume-off")),
  tags$br(), tags$br(),
  fluidRow(
    column(
      width = 4,
      sliderInput("zoom", "Zoom (pixels per second)", min = 0, max = 500, value = 0)
    ),
    column(
      width = 8,
      tags$label("Regions"),
      tags$br(),
      actionButton("add_regions", "Add 3 random regions", icon = icon("plus")),
      actionButton("clear_regions", "Clear all regions", icon = icon("trash")),
      tags$p(
        tags$small("Drag on the waveform to create a region, drag its edges to resize it, ",
                   "click on it to select it and double click on it to remove it.")
      )
    )
  ),
  tags$h4("Selected region: input$my_ws_selected_region"),
  tableOutput("selected_region"),
  tags$h4("All regions: input$my_ws_regions"),
  tableOutput("regions")
)

server <- function(input, output, session) {

  output$my_ws <- renderWavesurfer({
    req(input$audio)
    wavesurfer(
      paste0("wav/", input$audio),
      annotations = initial_regions,
      waveColor = "#4d6fa8",
      progressColor = "#1f3a68"
    ) %>%
      ws_regions()
  })

  # plugins
  observe({
    input$my_ws_is_ready
    plugins <- input$plugins
    if ("timeline" %in% plugins) ws_timeline("my_ws") else ws_destroy_timeline("my_ws")
    if ("spectrogram" %in% plugins) ws_spectrogram("my_ws", colorMap = "magma", labels = TRUE) else ws_destroy_spectrogram("my_ws")
    if ("minimap" %in% plugins) ws_minimap("my_ws", height = 30) else ws_destroy_minimap("my_ws")
    if ("cursor" %in% plugins) ws_cursor("my_ws") else ws_destroy_cursor("my_ws")
  })

  # playback
  observeEvent(input$play, ws_play("my_ws"))
  observeEvent(input$pause, ws_pause("my_ws"))
  observeEvent(input$stop, ws_stop("my_ws"))
  observeEvent(input$skip_backward, ws_skip_backward("my_ws", 2))
  observeEvent(input$skip_forward, ws_skip_forward("my_ws", 2))
  observeEvent(input$mute, ws_toggle_mute("my_ws"))
  observeEvent(input$zoom, ws_zoom("my_ws", input$zoom), ignoreInit = TRUE)

  # add regions from R
  observeEvent(input$add_regions, {
    req(input$my_ws_duration)
    start <- sort(runif(3, min = 0, max = input$my_ws_duration - 1))
    new_regions <- data.frame(
      start = start,
      end = start + runif(3, min = 0.2, max = 1),
      label = paste("random", input$add_regions, c("a", "b", "c"))
    )
    ws_add_regions("my_ws", new_regions, color = "rgba(0, 170, 90, 0.4)")
  })

  # remove all regions from R
  observeEvent(input$clear_regions, ws_clear_regions("my_ws"))

  # the regions as they are in the browser
  output$selected_region <- renderTable(input$my_ws_selected_region, digits = 2)
  output$regions <- renderTable(input$my_ws_regions, digits = 2)
}

shinyApp(ui = ui, server = server)
