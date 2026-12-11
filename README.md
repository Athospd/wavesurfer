
<!-- README.md is generated from README.Rmd. Please edit that file -->

# wavesurfer <img src="man/figures/logo.png" align="right" height="139" alt="wavesurfer logo" />

An interactive audio player, visualizer and recorder for R and Shiny.
**wavesurfer** is an R interface to the
[wavesurfer.js](https://wavesurfer.xyz) JavaScript library
([GitHub](https://github.com/katspaugh/wavesurfer.js)), built on
[htmlwidgets](https://www.htmlwidgets.org/). It works well with the pipe
(`%>%`) and inside Shiny apps.

> **Upgraded to wavesurfer.js 8.1.1.** The package was moved from
> wavesurfer.js 3 to the latest wavesurfer.js 8, which gives a faster,
> modern waveform renderer and new plugins such as microphone recording.

## Apps

### Record audio and pass it to R

Record with the microphone in the browser. When you stop, the recording
is sent to R as a 16 kHz mono 16-bit PCM WAV file.

``` r
shiny::runApp(system.file("app", "microphone.R", package = "wavesurfer"))
```

<img src="inst/img/record.gif" alt="Recording audio with the microphone and passing it to R">

### Record and transcribe offline

Record speech and transcribe it offline on your own machine with
[audio.tstt](https://github.com/bnosac/audio.tstt), in English or in
many other languages.

``` r
# install.packages("bslib")
# remotes::install_github("bnosac/audio.tstt")
shiny::runApp(system.file("app", "transcribe.R", package = "wavesurfer"), launch.browser = TRUE)
```

<img src="inst/img/transcribe.gif" alt="Recording speech and transcribing it">

### Play Opus files

Upload an `.opus` file, view its waveform and timeline, and listen to
it. The browser decodes the audio.

``` r
shiny::runApp(system.file("app", "opus.R", package = "wavesurfer"))
```

<img src="inst/img/opus.gif" alt="Playing an Opus file">

> Browsers only let pages use the microphone after asking for
> permission. The RStudio Viewer does not show that prompt, so open the
> recording apps in your web browser (`launch.browser = TRUE`, or *Run
> External* in RStudio).

## What can it do?

- **Play audio** from a file or URL: play, pause, stop, skip, seek,
  zoom, volume, mute and playback rate
- **Style the waveform**: wave, progress, cursor and background colours,
  bar width, gaps and height
- **Record from the microphone** with a live waveform and get the
  recording in R as a WAV file (`ws_microphone()`)
- **Annotate audio with regions**: draw, add and clear regions and read
  them back in Shiny as a `data.frame` (`ws_regions()`,
  `ws_add_regions()`)
- **Show a spectrogram** with built-in or custom colour maps
  (`ws_spectrogram()`)
- **Add plugins**: minimap, timeline and hover cursor with time
  (`ws_minimap()`, `ws_timeline()`, `ws_cursor()`)
- **React to events** from JavaScript (`ws_on()`, `ws_un()`) and to
  Shiny inputs such as the current time and selected region
- **Annotate a folder of audio files** with a ready-made app
  (`annotator_app()`)

## Installation

Install the development version from GitHub:

``` r
# install.packages("remotes")
remotes::install_github("bnosac/wavesurfer")
```

## Using it in Shiny

``` r
library(shiny)
library(wavesurfer)

ui <- fluidPage(
  wavesurferOutput("my_ws"),
  tags$p("Press the space bar to toggle play/pause."),
  actionButton("mute", "Mute", icon = icon("volume-off"))
)

server <- function(input, output, session) {
  output$my_ws <- renderWavesurfer({
    wavesurfer(audio = "http://ia902606.us.archive.org/35/items/shortpoetry_047_librivox/song_cjrg_teasdale_64kb.mp3") %>%
      ws_set_wave_color("#5511aa") %>%
      ws_spectrogram() %>%
      ws_cursor()
  })
  observeEvent(input$mute, {
    ws_toggle_mute("my_ws")
  })
}

shinyApp(ui = ui, server = server)
```

### Recording from the microphone

``` r
ui <- fluidPage(
  wavesurferOutput("my_ws"),
  actionButton("start", "Record", icon = icon("microphone")),
  actionButton("stop", "Stop", icon = icon("stop")),
  verbatimTextOutput("recording")
)

server <- function(input, output, session) {
  output$my_ws <- renderWavesurfer({
    wavesurfer() %>% ws_microphone(parameters = list(scrollingWaveform = TRUE))
  })
  observeEvent(input$start, ws_microphone_start("my_ws"))
  observeEvent(input$stop, ws_microphone_stop("my_ws"))
  # after stopping: a list with the path to the WAV file, its duration, sample rate, ...
  output$recording <- renderPrint(str(input$my_ws_microphone))
}

shinyApp(ui = ui, server = server)
```

## More examples

### annotator_app()

`annotator_app()` is a quick way to start annotating your audio. It
needs two inputs:

- `wavs_folder`: the path to the folder with the `.wav` files.
- `annotations_folder`: the folder where the annotations are saved (as
  an `.rds` file containing a `data.frame`).

``` r
annotator_app(
  wavs_folder = system.file("wav", package = "wavesurfer"),
  annotations_folder = tempdir()
)
```

### Annotator

``` r
wavesurfer::runExample("annotator")
```

<img src="inst/img/annotator.gif" alt="Annotator example">

### Plugins

``` r
wavesurfer::runExample("plugins")
```

<img src="inst/img/plugins.gif" alt="Plugins example">

### Wave decorations

``` r
wavesurfer::runExample("decoration")
```

<img src="inst/img/decoration.gif" alt="Wave decoration example">

The other examples are `"regions"` and `"microphone"`.

## Credits

This package was started by [Athos Damiani](https://github.com/Athospd)
([athospd/wavesurfer](https://github.com/Athospd/wavesurfer)). This
version upgrades it to wavesurfer.js 8 and adds microphone recording,
transcription and Opus apps.

It was made possible by:

- the [wavesurfer.js](https://wavesurfer.xyz) library by
  [katspaugh](https://github.com/katspaugh);
- the [htmlwidgets](https://www.htmlwidgets.org/) package;
- [this tutorial](https://deanattali.com/blog/htmlwidgets-tips/) by
  [Dean Attali](https://deanattali.com/) and his
  [timevis](https://github.com/daattali/timevis) package;
- [this annotator](https://github.com/CrowdCurio/audio-annotator), which
  inspired the spectrogram visualization;
- [wikiaves.com.br](https://wikiaves.com.br), the source of the bird
  sound examples.
