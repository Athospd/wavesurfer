#' annotator_app
#'
#' Launch a shiny application to annotate the audio files of a folder.
#' Regions are created by dragging on the spectrogram or suggested automatically
#' (requires the \code{tuneR} package) and are saved as .rds files in \code{annotations_folder}.
#'
#' @param wavs_folder a character. The folder with the .wav files to annotate.
#' @param annotations_folder a character. The folder where the annotations are saved (as .rds files).
#' Default is the working directory.
#'
#' @return A shiny app object.
#'
#' @examples
#' if (interactive()) {
#'   annotator_app(
#'     wavs_folder = system.file("wav", package = "wavesurfer"),
#'     annotations_folder = tempdir()
#'   )
#' }
#'
#' @import shiny
#' @export
annotator_app <- function(wavs_folder, annotations_folder = getwd()) {
  wavs_folder <- normalizePath(wavs_folder, winslash = "/", mustWork = TRUE)
  dir.create(annotations_folder, showWarnings = FALSE, recursive = TRUE)
  annotations_folder <- normalizePath(annotations_folder, winslash = "/", mustWork = TRUE)

  # make the audio files available to shiny
  shiny::addResourcePath("wav", wavs_folder)

  audio_files <- function() {
    list.files(wavs_folder, pattern = "\\.wav$", ignore.case = TRUE)
  }
  annotation_file <- function(audio) {
    file.path(annotations_folder, sub("\\.wav$", ".rds", audio, ignore.case = TRUE))
  }

  ui <- fluidPage(
    titlePanel("Annotator"),
    fluidRow(
      column(
        width = 12,
        tags$p(tags$strong("Wavs folder: "), wavs_folder),
        tags$p(tags$strong("Annotations folder: "), annotations_folder)
      )
    ),
    fluidRow(
      column(
        width = 8,
        selectInput("audio", "Audio", choices = audio_files(), width = "100%")
      ),
      column(
        width = 4,
        checkboxInput("spectrogram", "Bigger spectrogram", value = FALSE),
        checkboxInput("auto_save", "Autosave when switching audios", value = TRUE)
      )
    ),
    wavesurferOutput("my_ws"),
    tags$br(),
    fluidRow(
      column(
        width = 5,
        actionButton("play", "", icon = icon("play")),
        actionButton("pause", "", icon = icon("pause")),
        actionButton("stop", "", icon = icon("stop")),
        actionButton("skip_backward", "", icon = icon("backward")),
        actionButton("skip_forward", "", icon = icon("forward")),
        actionButton("mute", "", icon = icon("volume-off")),
        tags$br(), tags$br(),
        actionButton("save", "Save", icon = icon("save"), class = "btn-success"),
        actionButton("clear_regions", "Clear all regions", icon = icon("trash"))
      ),
      column(
        width = 7,
        sliderInput("threshold", "Threshold for suggesting regions (fraction of the maximum amplitude)",
                    min = 0.01, max = 0.9, value = 0.15, step = 0.01, width = "100%"),
        textInput("label", "Label of the suggested regions", "suggested region"),
        actionButton("suggest_regions", "Suggest regions", icon = icon("scissors")),
        textOutput("suggest_regions_msg", inline = TRUE)
      )
    ),
    tags$hr(),
    fluidRow(
      column(
        width = 4,
        tags$h4("Audios"),
        tableOutput("audios")
      ),
      column(
        width = 8,
        tags$h4("Regions"),
        tableOutput("regions")
      )
    )
  )

  server <- function(input, output, session) {

    # the audio which is currently loaded, to know which audio to autosave when switching
    current_audio <- reactiveVal(NULL)
    saved <- reactiveVal(0)
    suggest_regions_msg <- reactiveVal("")

    save_annotations <- function(audio, regions) {
      if (is.null(audio) || is.null(regions)) return(invisible())
      if (nrow(regions) > 0) {
        regions$audio_id <- rep(audio, nrow(regions))
        saveRDS(regions, annotation_file(audio))
      } else if (file.exists(annotation_file(audio))) {
        file.remove(annotation_file(audio))
      }
      saved(isolate(saved()) + 1)
    }

    # when switching audios: save the regions of the previous audio (before the widget is rerendered)
    observeEvent(input$audio, {
      if (isTRUE(input$auto_save)) {
        save_annotations(current_audio(), input$my_ws_regions)
      }
      current_audio(input$audio)
      suggest_regions_msg("")
    }, priority = 10)

    output$my_ws <- renderWavesurfer({
      req(input$audio)

      # the annotations which were saved before
      annotations <- NULL
      if (file.exists(annotation_file(input$audio))) {
        annotations <- readRDS(annotation_file(input$audio))
      }

      wavesurfer(paste0("wav/", input$audio), annotations = annotations, visualization = "spectrogram") %>%
        ws_regions() %>%
        ws_minimap(height = 40, waveColor = "#F8766D", progressColor = "#00BFC4") %>%
        ws_cursor()
    })

    # controllers
    observeEvent(input$play, ws_play("my_ws"))
    observeEvent(input$pause, ws_pause("my_ws"))
    observeEvent(input$stop, ws_stop("my_ws"))
    observeEvent(input$mute, ws_toggle_mute("my_ws"))
    observeEvent(input$skip_forward, ws_skip_forward("my_ws", 3))
    observeEvent(input$skip_backward, ws_skip_backward("my_ws", 3))

    # bigger spectrogram below the main visualization
    observe({
      input$my_ws_is_ready
      if (input$spectrogram) ws_spectrogram("my_ws", labels = TRUE, height = 256) else ws_destroy_spectrogram("my_ws")
    })

    observeEvent(input$save, save_annotations(input$audio, input$my_ws_regions))

    observeEvent(input$clear_regions, ws_clear_regions("my_ws"))

    # suggest regions with a simple energy based detector
    observeEvent(input$suggest_regions, {
      if (!requireNamespace("tuneR", quietly = TRUE)) {
        suggest_regions_msg("Suggesting regions requires the tuneR package: install.packages('tuneR')")
        return()
      }
      regions <- detect_regions(file.path(wavs_folder, input$audio), threshold = input$threshold)
      if (nrow(regions) == 0) {
        suggest_regions_msg("No regions found, try a lower threshold.")
        return()
      }
      regions$audio_id <- rep(input$audio, nrow(regions))
      regions$label <- rep(input$label, nrow(regions))
      ws_add_regions("my_ws", regions, color = "rgba(0, 170, 90, 0.4)")
      suggest_regions_msg(sprintf("%s regions found.", nrow(regions)))
    })
    output$suggest_regions_msg <- renderText(suggest_regions_msg())

    output$audios <- renderTable({
      saved()
      audios <- audio_files()
      data.frame(audio = audios, annotated = file.exists(annotation_file(audios)))
    })

    output$regions <- renderTable(input$my_ws_regions, digits = 2)
  }

  shinyApp(ui = ui, server = server)
}

# Find the loud parts of a .wav file: the parts where the (smoothed) amplitude
# envelope is above `threshold` times its maximum. Regions closer than `max_gap`
# seconds are merged and regions shorter than `min_duration` seconds are dropped.
detect_regions <- function(file, threshold = 0.15, min_duration = 0.1, max_gap = 0.15, window = 0.02) {
  wav <- tuneR::readWave(file)
  x <- abs(as.numeric(if (wav@stereo) (wav@left + wav@right) / 2 else wav@left))
  n <- max(1, round(window * wav@samp.rate))
  envelope <- vapply(split(x, ceiling(seq_along(x) / n)), max, numeric(1))
  envelope <- as.numeric(stats::filter(envelope, rep(1 / 3, 3), sides = 2))
  envelope[is.na(envelope)] <- 0
  runs <- rle(envelope > threshold * max(envelope))
  ends <- cumsum(runs$lengths) * window
  starts <- ends - runs$lengths * window
  regions <- data.frame(start = starts[runs$values], end = ends[runs$values])
  if (nrow(regions) > 1) {
    # merge regions which are close to each other
    group <- cumsum(c(TRUE, regions$start[-1] - regions$end[-nrow(regions)] > max_gap))
    regions <- data.frame(start = as.numeric(tapply(regions$start, group, min)),
                          end = as.numeric(tapply(regions$end, group, max)))
  }
  regions[regions$end - regions$start >= min_duration, , drop = FALSE]
}
