# wavesurfer 0.2.0

## Upgrade to wavesurfer.js 8.1.1

- The widget now uses wavesurfer.js 8.1.1 (it used a modified wavesurfer.js 3). The regions, spectrogram, minimap, timeline, hover (cursor) and record plugins are included.
- The `wavesurfer()` arguments `forceDecode`, `loopSelection` and `maxCanvasWidth` are ignored, because wavesurfer.js 7 and later no longer use them.
- `ws_annotator()` and `ws_region_labeller()` are removed. Use `annotator_app()` to annotate a folder of audio files.
- The examples only use files which are shipped with the package. The tidyr, tibble, shinyjs and shinyWidgets imports are dropped.

## Microphone recording

- `ws_microphone()` uses the record plugin and draws the waveform of the microphone live. Pass options such as `list(scrollingWaveform = TRUE)` with `parameters`.
- `ws_microphone_start()` and `ws_microphone_stop()` start and stop recording.
- When the recording stops, it is sent to R as a 16 kHz mono 16-bit PCM WAV file. `input$<id>_microphone` gives a list with the path to the file, its type, size, duration, sample rate, number of channels and bits.

## New apps

- `inst/app/microphone.R`: record audio and pass it to R.
- `inst/app/transcribe.R`: record speech and transcribe it offline with the audio.tstt package. It opens in the web browser, because the RStudio Viewer does not ask permission to use the microphone.
- `inst/app/opus.R`: upload an `.opus` file, view its waveform and listen to it.

## Other changes

- New logo and README with GIFs of the apps.
- Jan Wijffels (BNOSAC) is now the maintainer. The package was started by Athos Damiani.
- URL and BugReports point to https://github.com/bnosac/wavesurfer.

# wavesurfer 0.1.0

- First version by Athos Damiani: an htmlwidget for wavesurfer.js with Shiny support, plugins and `annotator_app()`.
