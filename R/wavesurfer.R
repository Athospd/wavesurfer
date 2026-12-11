#' Create a soundwave visualization
#'
#' \code{wavesurfer} is an interactive soundwave player and visualizer with rich set of
#' plugins and tools. It works well with pipe (%>%) and can be used in Shiny. It is an interface of \href{https://wavesurfer-js.org}{'wavesurfer.js'}
#' JavaScript library and it is based on \href{http://www.htmlwidgets.org/}{'htmlwidgets'} R package.
#'
#' The widget is built on 'wavesurfer.js' version 8.1.1.
#' See also \href{https://wavesurfer.xyz/docs/types/wavesurfer.WaveSurferOptions}{https://wavesurfer.xyz/docs/types/wavesurfer.WaveSurferOptions}
#' for the original JS documentation.
#'
#' @param audio a character. A path or a URL for the audio. E.g. "path/to/audio.mp3"
#'  or "https://wavesurfer-js.org/example/media/demo.wav".
#' @param playPauseWithSpaceBar a logical. If TRUE, spacebar toggle play/pause. Default is TRUE.
#' @param audioRate a numeric. Speed at which to play audio. Lower number is
#' slower. Default is 1.
#' @param autoCenter If a scrollbar is present, center the waveform around the
#' progress. Defaults to TRUE.
#' @param backgroundColor a character. The background color of the widget. Default is NULL (transparent).
#' @param barHeight a numeric. Height of the waveform bars. Higher number than 1
#' will increase the waveform bar heights. Default is 1.
#' @param barGap a numeric. The optional spacing between bars of the wave.
#' @param barWidth a numeric. If specified, the waveform will be drawn like
#' this: ▁ ▂ ▇ ▃ ▅ ▂
#' @param cursorColor a character. The fill color of the cursor indicating the playhead
#' position. Default is '#333333'.
#' @param fillParent a logical. Whether to fill the entire container or draw only
#' according to minPxPerSec. Defaults to TRUE.
#' @param forceDecode Ignored. Not used anymore since 'wavesurfer.js' 7.
#' @param hideScrollbar a logical. Whether to hide the horizontal scrollbar when one
#' would normally be shown. Defaults to FALSE.
#' @param interact  a logical. Whether the mouse interaction will be enabled at
#' initialization. Defaults to TRUE.
#' @param loopSelection Ignored. Not used anymore since 'wavesurfer.js' 7.
#' @param maxCanvasWidth Ignored. Not used anymore since 'wavesurfer.js' 7.
#' @param minPxPerSec a numeric. Minimum number of pixels per second of audio.
#' Default is 50.
#' @param normalize a logical. If TRUE, normalize by the maximum peak instead of 1.
#' @param progressColor a character. The fill color of the part of the waveform
#' behind the cursor. When `progressColor` and `waveColor` are
#' the same the progress wave is not rendered at all. Default is '#555555'.
#' @param responsive Ignored. Since 'wavesurfer.js' 7 the waveform is always
#' redrawn when the window is resized.
#' @param scrollParent a logical. Whether to scroll the container with a
#' lengthy waveform. Otherwise the waveform is shrunk to the container width
#' (see `fillParent`). Defaults to FALSE.
#' @param skipLength a numeric. Number of seconds to skip with the
#' \code{\link[wavesurfer]{ws_skip_forward}} and \code{\link[wavesurfer]{ws_skip_backward}}
#' functions. Default is 2 seconds.
#' @param splitChannels a logical. Render with seperate waveforms for the
#' channels of the audio. Defaults to FALSE.
#' @param waveColor a character. The fill color of the waveform after the
#' cursor. Default is '#999999'.
#' @param width Fixed width for timeline (in css units).
#' @param height Fixed height for timeline (in css units).
#' @param elementId Use an explicit element ID for the widget (rather than an
#' automatically generated one). Ignored when used in a Shiny app.
#' @param annotations a data.frame with columns "audio_id" (character), "region_id"
#' (character), "start" (numeric), "end" (numeric), "label" (character) and optionally
#' "color" (character). The rows represents the annotated regions of the audio.
#' @param visualization a character. Either 'wave', 'spectrogram' or 'invisible'. The type of
#' the main visualization. Default is 'wave'.
#'
#'@section Plugins:
#' The following plugins are implemented:
#' \itemize{
#'   \item{\strong{\code{\link[wavesurfer]{ws_regions}}}} - Adds ability to display
#'   and interact with audio regions. Regions are visual overlays that can be resized
#'   and dragged around the waveform. Regions can be added and removed
#'   with \code{\link[wavesurfer]{ws_add_regions}} and \code{\link[wavesurfer]{ws_clear_regions}}.
#'   \item{\strong{\code{\link[wavesurfer]{ws_timeline}}}} - Adds a nice simple timeline to
#'   your waveform.
#'   \item{\strong{\code{\link[wavesurfer]{ws_minimap}}}} - Adds a minimap preview of your waveform.
#'   \item{\strong{\code{\link[wavesurfer]{ws_spectrogram}}}} - Shows a spectrogram for your waveform right below it.
#'   \item{\strong{\code{\link[wavesurfer]{ws_cursor}}}} - Shows a vertical line and the time where the mouse hovers (hover plugin).
#'   \item{\strong{\code{\link[wavesurfer]{ws_microphone}}}} - Visualizes audio input from a microphone (record plugin).
#' }
#'
#' @return A wavesurfer visualization \code{htmlwidgets} object
#'
#' @examples
#' if (interactive()) {
#'   library(shiny)
#'   library(wavesurfer)
#'
#'   # the audio files which are shipped with the package
#'   shiny::addResourcePath("wav", system.file("wav", package = "wavesurfer"))
#'   annotations <- data.frame(audio_id = NA, region_id = c("r1", "r2"),
#'                             start = c(1, 4), end = c(2.5, 5), label = c("call", "noise"))
#'
#'   ui <- fluidPage(
#'     wavesurferOutput("my_ws"),
#'     actionButton("play_pause", "Play / pause", icon = icon("play")),
#'     actionButton("add", "Add a region", icon = icon("plus")),
#'     actionButton("clear", "Clear regions", icon = icon("trash")),
#'     tableOutput("regions")
#'   )
#'   server <- function(input, output, session) {
#'     output$my_ws <- renderWavesurfer({
#'       wavesurfer("wav/Megascops-choliba-36681.wav", annotations = annotations) %>%
#'         ws_regions() %>%
#'         ws_timeline() %>%
#'         ws_cursor()
#'     })
#'     observeEvent(input$play_pause, ws_play_pause("my_ws"))
#'     observeEvent(input$add, {
#'       ws_add_regions("my_ws", data.frame(start = 10, end = 12, label = "added from R"))
#'     })
#'     observeEvent(input$clear, ws_clear_regions("my_ws"))
#'     output$regions <- renderTable(input$my_ws_regions)
#'   }
#'   shinyApp(ui = ui, server = server)
#'
#'   # more examples
#'   wavesurfer::runExample("regions")
#'   wavesurfer::runExample("annotator")
#' }
#'
#' @import htmlwidgets
#'
#' @export
wavesurfer <- function(audio = NULL,
                       playPauseWithSpaceBar = TRUE,
                       audioRate = 1,
                       autoCenter = TRUE,
                       backgroundColor = NULL,
                       barHeight = 1,
                       barGap = NULL,
                       barWidth = NULL,
                       cursorColor = '#333',
                       fillParent = TRUE,
                       forceDecode = FALSE,
                       hideScrollbar = FALSE,
                       interact = TRUE,
                       loopSelection = TRUE,
                       maxCanvasWidth = 4000,
                       minPxPerSec = 20,
                       normalize = FALSE,
                       progressColor = '#555',
                       responsive = FALSE,
                       scrollParent = FALSE,
                       skipLength = 2,
                       splitChannels = FALSE,
                       waveColor = '#999',
                       width = NULL,
                       height = NULL,
                       elementId = NULL,
                       annotations = NULL,
                       visualization = 'wave') {

  settings = list(
    playPauseWithSpaceBar = playPauseWithSpaceBar,
    audioRate = audioRate,
    autoCenter = autoCenter,
    backgroundColor = backgroundColor,
    barHeight = barHeight,
    barGap = barGap,
    barWidth = barWidth,
    cursorColor = cursorColor,
    fillParent = fillParent,
    forceDecode = forceDecode,
    hideScrollbar = hideScrollbar,
    interact = interact,
    loopSelection = loopSelection,
    maxCanvasWidth = maxCanvasWidth,
    minPxPerSec = minPxPerSec,
    normalize = normalize,
    progressColor = progressColor,
    responsive = responsive,
    scrollParent = scrollParent,
    skipLength = skipLength,
    splitChannels = splitChannels,
    waveColor = waveColor,
    visualization = visualization
  )

  annotations <- prepare_annotations(annotations)

  # forward options using x
  x = list(
    audio = audio,
    settings = settings,
    annotations = annotations
  )

  x$api <- list()

  # create widget
  htmlwidgets::createWidget(
    name = 'wavesurfer',
    x,
    width = width,
    height = height,
    package = 'wavesurfer',
    elementId = elementId,
    sizingPolicy = sizingPolicy(
      defaultHeight = "100%",
      viewer.fill = TRUE,
      browser.fill = TRUE,
      knitr.defaultWidth = 700
    )
  )
}

#' Shiny bindings for wavesurfer
#'
#' Output and render functions for using wavesurfer within Shiny
#' applications and interactive Rmd documents.
#'
#' @param outputId output variable to read from
#' @param width,height Must be a valid CSS unit (like \code{'100\%'},
#'   \code{'400px'}, \code{'auto'}) or a number, which will be coerced to a
#'   string and have \code{'px'} appended.
#' @param expr An expression that generates a wavesurfer
#' @param env The environment in which to evaluate \code{expr}.
#' @param quoted Is \code{expr} a quoted expression (with \code{quote()})? This
#'   is useful if you want to save an expression in a variable.
#'
#' @name wavesurfer-shiny
#'
#' @export
wavesurferOutput <- function(outputId, width = '100%', height = '128px'){
  htmlwidgets::shinyWidgetOutput(outputId, 'wavesurfer', width, height, package = 'wavesurfer')
}

#' @rdname wavesurfer-shiny
#' @export
renderWavesurfer <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) { expr <- substitute(expr) } # force quoted
  htmlwidgets::shinyRenderWidget(expr, wavesurferOutput, env, quoted = TRUE)
}

#' runExample
#'
#' Launch shiny example applications.
#'
#' Note that the \pkg{shiny} package also has a function called \code{runExample}.
#' If \pkg{shiny} is attached after \pkg{wavesurfer}, call it as \code{wavesurfer::runExample()}.
#'
#' @param display.mode The mode in which to display the example. Defaults to showcase, but may be set to normal to see the example without code or commentary.
#' @param example The example app to launch: "regions", "annotator", "microphone", "plugins", "decoration".
#' Default is "regions".
#'
#' @examples
#' if (interactive()) {
#'   wavesurfer::runExample("regions")
#' }
#'
#' @export
runExample <- function(example = c("regions", "annotator", "microphone", "plugins", "decoration"), display.mode = "showcase") {
  appDir <- system.file("example", package = "wavesurfer")
  if (appDir == "") {
    stop("Could not find example directory. Try re-installing `wavesurfer`.", call. = FALSE)
  }

  shiny::runApp(paste0(appDir, "/", example[1], ".R"), display.mode = display.mode)
}
