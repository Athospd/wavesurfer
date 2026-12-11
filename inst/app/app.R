library(shiny)
library(wavesurfer)

# the audio files which are shipped with the package and a folder to save the annotations
wav_folder <- system.file("wav", package = "wavesurfer")
shiny::addResourcePath("wavs", wav_folder)
annotation_folder <- file.path(tempdir(), "wavesurfer-annotations")
dir.create(annotation_folder, showWarnings = FALSE, recursive = TRUE)

annotation_file <- function(audio) {
  file.path(annotation_folder, sub("\\.wav$", ".rds", audio))
}

ui <- fluidPage(
  titlePanel("Annotator"),

  selectInput("species", "Species", choices = unique(sub("-[0-9]+\\.wav$", "", list.files(wav_folder, pattern = "\\.wav$"))), width = "100%"),
  uiOutput("audio_ui"),

  actionButton("minimap", "Minimap", icon = icon("map")),
  actionButton("spectrogram", "Spectrogram", icon = icon("chart-area")),
  actionButton("regions", "Regions", icon = icon("square")),
  actionButton("cursor", "Cursor", icon = icon("arrow-pointer")),
  actionButton("timeline", "Timeline", icon = icon("clock")),
  tags$br(), tags$br(),

  wavesurferOutput("my_ws"),
  tags$br(),
  actionButton("play", "Play", icon = icon("play")),
  actionButton("pause", "Pause", icon = icon("pause")),
  actionButton("mute", "Mute", icon = icon("volume-off")),
  actionButton("stop", "Stop", icon = icon("stop")),
  actionButton("save", "Save", icon = icon("save")),
  tags$br(),
  sliderInput("zoom", "Zoom", min = 1, max = 1000, value = 50),
  tags$p(tags$strong("Annotations are saved in: "), annotation_folder),
  verbatimTextOutput("regions_out"),
  verbatimTextOutput("current_region")
)

server <- function(input, output, session) {

  output$audio_ui <- renderUI({
    req(input$species)
    selectInput("audio", "Audio", choices = list.files(wav_folder, pattern = paste0("^", input$species)), width = "100%")
  })

  output$my_ws <- renderWavesurfer({
    req(input$audio)
    annotations <- NULL
    if (file.exists(annotation_file(input$audio))) {
      annotations <- readRDS(annotation_file(input$audio))
    }
    wavesurfer(paste0("wavs/", input$audio), annotations = annotations, visualization = "spectrogram") %>%
      ws_regions()
  })

  observeEvent(input$play, ws_play("my_ws"))
  observeEvent(input$pause, ws_pause("my_ws"))
  observeEvent(input$mute, ws_toggle_mute("my_ws"))
  observeEvent(input$stop, ws_stop("my_ws"))
  observeEvent(input$zoom, ws_zoom("my_ws", input$zoom), ignoreInit = TRUE)

  observeEvent(input$minimap, ws_minimap("my_ws"))
  observeEvent(input$spectrogram, ws_spectrogram("my_ws"))
  observeEvent(input$timeline, ws_timeline("my_ws"))
  observeEvent(input$cursor, ws_cursor("my_ws"))
  observeEvent(input$regions, ws_regions("my_ws"))

  observeEvent(input$save, {
    req(input$audio, input$my_ws_regions)
    regions <- input$my_ws_regions
    regions$audio_id <- rep(input$audio, nrow(regions))
    saveRDS(regions, annotation_file(input$audio))
    showNotification(sprintf("Saved %s regions to %s", nrow(regions), annotation_file(input$audio)))
  })

  output$current_region <- renderPrint(input$my_ws_selected_region)
  output$regions_out <- renderPrint(input$my_ws_regions)
}

shinyApp(ui = ui, server = server)
