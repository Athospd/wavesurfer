## install.packages("bslib")
## remotes::install_github("bnosac/audio.tstt")
## remotes::install_github("bnosac/wavesurfer")
library(shiny)
library(bslib)
library(wavesurfer)
library(audio.tstt)

# Shiny app which records audio with the microphone and transcribes it offline with audio.tstt
#   shiny::runApp(system.file("app", "transcribe.R", package = "wavesurfer"))
# The recording is sent from the browser to R as a 16 kHz mono 16-bit PCM WAV file, such that it can be transcribed with tstt
# Download (only the first time) and load the tstt models when the app starts,

Sys.setenv(TRANSCRIBE_MODEL_DIR = tools::R_user_dir("wavesurfer", which = "cache"))
path <- tstt_download_model("tiny")
path <- tstt_download_model("accurate")
path <- tstt_download_model("cohere_nano")

# accent colour of the app: buttons and the waveform
accent <- "#0E7C86"

css <- "
.rec-dot { display: inline-block; width: .7rem; height: .7rem; border-radius: 50%;
           background: #dc3545; margin-right: .4rem; animation: rec-pulse 1.2s ease-in-out infinite; }
@keyframes rec-pulse { 0%, 100% { opacity: 1; } 50% { opacity: .25; } }
.wave-box { background: var(--bs-tertiary-bg); border-radius: .5rem; padding: .5rem; }
.transcription-text { font-size: 1.15rem; line-height: 1.6; white-space: pre-wrap;
                      overflow-wrap: anywhere; overflow-x: hidden; margin: 0; }
.placeholder-text { color: var(--bs-secondary-color); font-style: italic; }
audio { width: 100%; }
"

# copy the transcription text to the clipboard
copy_js <- "
function copyTranscription(btn) {
  var el = document.getElementById('transcription_text');
  if (!el) return;
  navigator.clipboard.writeText(el.innerText).then(function() {
    var old = btn.innerHTML;
    btn.innerHTML = 'Copied!';
    setTimeout(function() { btn.innerHTML = old; }, 1500);
  });
}
"

ui <- page_sidebar(
  title = tags$span(icon("wave-square"), "Record and transcribe"),
  theme = bs_theme(version = 5, preset = "shiny", primary = accent),
  fillable = FALSE,
  tags$head(tags$style(HTML(css)), tags$script(HTML(copy_js))),
  sidebar = sidebar(
    title = "Settings",
    selectInput("model", "Model",
                choices = c("tiny (English, 14 MB)" = "tiny",
                            "accurate (English, 117 MB)" = "accurate",
                            "cohere_nano (multilingual, 446 MB)" = "cohere_nano"),
                selected = "cohere_nano"),
    conditionalPanel("input.model == 'cohere_nano'",
                     selectInput("language", "Language",
                                 choices = c("auto", "en", "nl", "fr", "de", "es", "it", "pt",
                                             "pl", "el", "ar", "ja", "zh", "ko", "vi"))),
    tags$small(class = "text-muted",
               "Transcription runs offline on this machine. Press Record, speak, and press Stop to transcribe.")
  ),
  card(
    card_header(class = "d-flex justify-content-between align-items-center",
                "Microphone",
                uiOutput("status", inline = TRUE)),
    div(class = "wave-box", wavesurferOutput("my_ws", height = "128px")),
    div(class = "d-flex gap-2 mt-2",
        actionButton("record", "Record", icon = icon("microphone"), class = "btn-primary btn-lg"))
  ),
  card(
    card_header(class = "d-flex justify-content-between align-items-center",
                "Transcription",
                tags$button(class = "btn btn-sm btn-outline-secondary", onclick = "copyTranscription(this)",
                            icon("copy"), "Copy")),
    uiOutput("transcription"),
    card_footer(uiOutput("player"))
  )
)

server <- function(input, output, session) {

  output$my_ws <- renderWavesurfer({
    wavesurfer(waveColor = accent, progressColor = accent) %>%
      ws_microphone(parameters = list(scrollingWaveform = TRUE))
  })

  is_recording <- reactive(isTRUE(input$my_ws_is_recording))

  # one button which starts or stops the recording
  observeEvent(input$record, {
    if (is_recording()) ws_microphone_stop("my_ws") else ws_microphone_start("my_ws")
  })
  observeEvent(is_recording(), {
    if (is_recording()) {
      updateActionButton(session, "record", label = "Stop", icon = icon("stop"))
    } else {
      updateActionButton(session, "record", label = "Record", icon = icon("microphone"))
    }
  })

  output$status <- renderUI({
    if (is_recording()) {
      tags$span(class = "text-danger fw-semibold", tags$span(class = "rec-dot"), "Recording")
    } else {
      tags$span(class = "text-muted", "Idle")
    }
  })

  # input$my_ws_microphone is set when the recording is stopped:
  # a list with the path to the WAV file, its duration, sample rate, ...
  transcription <- eventReactive(input$my_ws_microphone, {
    rec <- input$my_ws_microphone
    model <- tstt(input$model)
    withProgress(message = "Transcribing", {
      predict(model, newdata = rec$datapath, language = input$language, threads = 2)
    })
  })

  output$transcription <- renderUI({
    if (is.null(input$my_ws_microphone)) {
      return(tags$p(class = "placeholder-text", "Your transcription will appear here."))
    }
    x <- transcription()
    text <- paste(x$text, collapse = "\n")
    tagList(
      tags$p(id = "transcription_text", class = "transcription-text",
             if (nzchar(trimws(text))) text else tags$span(class = "placeholder-text", "No speech detected.")),
      tags$small(class = "text-muted",
                 sprintf("%.1f seconds of audio, transcribed in %.2f seconds with model %s",
                         x$duration, as.numeric(x$timing$duration), isolate(input$model)))
    )
  })

  # listen to the recording which was sent to R
  output$player <- renderUI({
    rec <- req(input$my_ws_microphone)
    tags$audio(controls = NA, src = sprintf("data:%s;base64,%s", rec$type,
               jsonlite::base64_enc(readBin(rec$datapath, "raw", file.size(rec$datapath)))))
  })
}

# open in the system web browser: the RStudio viewer does not ask permission to use the microphone
shinyApp(ui = ui, server = server, options = list(launch.browser = TRUE))
