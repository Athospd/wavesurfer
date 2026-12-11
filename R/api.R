#' ws_add_regions
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param annotations a data.frame with columns "audio_id" (character), "region_id"
#' (character), "start" (numeric), "end" (numeric), "label" (character) and optionally
#' "color" (character). The rows represents the annotated regions of the audio.
#' @param color a character with a CSS color, e.g. 'rgba(250, 200, 10, 0.5)'. If given,
#' overrides the "color" column of \code{annotations}. Default is 'rgba(217, 0, 163, 0.5)'.
#'
#' @export
ws_add_regions <- function(id, annotations = NULL, color = NULL) {
  annotations <- prepare_annotations(annotations, color = color)
  method <- "ws_add_regions"
  callJS()
}

#' ws_clear_regions
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_clear_regions <- function(id) {
  method <- "ws_clear_regions"
  callJS()
}

#' ws_play
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param start numeric. The second of where it should start to play.
#' @param end numeric. The second of where it should stop to play.
#'
#' @export
ws_play <- function(id, start = NULL, end = NULL) {
  method <- "ws_play"
  callJS()
}

#' ws_pause
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_pause <- function(id) {
  method <- "ws_pause"
  callJS()
}

#' ws_play_pause
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_play_pause <- function(id) {
  method <- "ws_play_pause"
  callJS()
}

#' ws_destroy
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_destroy <- function(id) {
  method <- "ws_destroy"
  callJS()
}

#' ws_empty
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_empty <- function(id) {
  method <- "ws_empty"
  callJS()
}

#' ws_set_mute
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param mute logical. Mute or unmute the sound. Default is TRUE (mute).
#'
#' @export
ws_set_mute <- function(id, mute = TRUE) {
  method <- "ws_set_mute"
  callJS()
}

#' ws_toggle_mute
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_toggle_mute <- function(id) {
  method <- "ws_toggle_mute"
  callJS()
}

#' ws_stop
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_stop <- function(id) {
  method <- "ws_stop"
  callJS()
}

#' ws_toggle_interaction
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_toggle_interaction <- function(id) {
  method <- "ws_toggle_interaction"
  callJS()
}

#' ws_toggle_scroll
#'
#' Toggle between fitting the whole audio in the width of the widget and a
#' scrollable waveform (with the current zoom level).
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_toggle_scroll <- function(id) {
  method <- "ws_toggle_scroll"
  callJS()
}

#' ws_skip
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param offset numeric. How many seconds to skip. Can be nagative.
#'
#' @export
ws_skip <- function(id, offset = NULL) {
  method <- "ws_skip"
  callJS()
}

#' ws_skip_backward
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param seconds numeric. How many seconds to skip backward.
#'
#' @export
ws_skip_backward <- function(id, seconds = NULL) {
  method <- "ws_skip_backward"
  callJS()
}

#' ws_skip_forward
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param seconds numeric. How many seconds to skip forward.
#'
#' @export
ws_skip_forward <- function(id, seconds = NULL) {
  method <- "ws_skip_forward"
  callJS()
}

#' ws_set_wave_color
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param color character. Hex (e.g. #4466fa) or name of a color (e.g. 'blue').
#'
#' @export
ws_set_wave_color <- function(id, color = NULL) {
  method <- "ws_set_wave_color"
  callJS()
}

#' ws_set_progress_color
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param color character. Hex (e.g. #4466fa) or name of a color (e.g. 'blue').
#'
#' @export
ws_set_progress_color <- function(id, color = NULL) {
  method <- "ws_set_progress_color"
  callJS()
}

#' ws_set_cursor_color
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param color character. Hex (e.g. #4466fa) or name of a color (e.g. 'blue').
#'
#' @export
ws_set_cursor_color <- function(id, color = NULL) {
  method <- "ws_set_cursor_color"
  callJS()
}

#' ws_set_background_color
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param color character. Hex (e.g. #4466fa) or name of a color (e.g. 'blue').
#'
#' @export
ws_set_background_color <- function(id, color = NULL) {
  method <- "ws_set_background_color"
  callJS()
}

#' ws_set_volume
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param new_volume numeric. The volume of the playback, between 0 (mute) and 1 (full volume).
#'
#' @export
ws_set_volume <- function(id, new_volume = NULL) {
  method <- "ws_set_volume"
  callJS()
}

#' ws_set_playback_rate
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param rate numeric. The speed of playback. 0.5 is half speed, 1 is normal speed, 2 is double speed and so on.
#'
#' @export
ws_set_playback_rate <- function(id, rate = NULL) {
  method <- "ws_set_playback_rate"
  callJS()
}

#' ws_set_height
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param height numeric. The height of the visualization.
#'
#' @export
ws_set_height <- function(id, height = NULL) {
  method <- "ws_set_height"
  callJS()
}

#' ws_zoom
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param px_per_sec numeric. Pixels per second.
#'
#' @export
ws_zoom <- function(id, px_per_sec = NULL) {
  method <- "ws_zoom"
  callJS()
}

#' ws_load
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param url character of the url of the sound.
#' @param peaks numeric vector (or a list of numeric vectors, one per channel). Optional. The peaks to draw the soundwave.
#' @param duration numeric. Optional. The duration of the audio in seconds. Useful in combination with \code{peaks}.
#'
#' @export
ws_load <- function(id, url, peaks = NULL, duration = NULL) {
  method <- "ws_load"
  callJS()
}

#' ws_seek_to
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param progress numeric. Seeks to a progress [0..1] (0 = beginning, 1 = end).
#'
#' @export
ws_seek_to <- function(id, progress) {
  method <- "ws_seek_to"
  callJS()
}

#' ws_seek_and_center
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param progress numeric. Seeks to a progress and centers view. [0..1] (0 = beginning, 1 = end).
#'
#' @export
ws_seek_and_center <- function(id, progress) {
  method <- "ws_seek_and_center"
  callJS()
}

#' ws_minimap
#'
#' @param id wavesurfer object or a character of its respective element id.
#' @param waveColor a character. The color of the wave in hexadecimal representation. Default is '#999'.
#' @param progressColor a character. The color of wave behind the progress bar. In hexadecimal representation. Default is '#555'.
#' @param height a numeric. The height in pixels of the minimap.
#'
#' @export
ws_minimap <- function(id, waveColor = '#999', progressColor = '#555', height = 30) {
  method <- "ws_minimap"
  callJS()
}

#' ws_destroy_minimap
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_destroy_minimap <- function(id) {
  method <- "ws_destroy_minimap"
  callJS()
}

#' ws_regions
#'
#' @param id wavesurfer object or a character of its respective element id.
#' @param dragSelection a logical. If TRUE lets you create regions by selecting areas
#' of the waveform with mouse. Useful for annotations. Default is TRUE.
#'
#' @export
ws_regions <- function(id, dragSelection = TRUE) {
  method <- "ws_regions"
  callJS()
}

#' ws_timeline
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_timeline <- function(id) {
  method <- "ws_timeline"
  callJS()
}

#' ws_destroy_timeline
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_destroy_timeline <- function(id) {
  method <- "ws_destroy_timeline"
  callJS()
}

#' ws_microphone
#'
#' Enables the 'record' plugin, which visualizes the audio of the microphone
#' in the waveform. Use \code{\link{ws_microphone_start}} and
#' \code{\link{ws_microphone_stop}} to start and stop the microphone.
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param parameters list. Options passed on to the record plugin, e.g.
#' \code{list(scrollingWaveform = TRUE)}.
#' See \href{https://wavesurfer.xyz/docs/types/plugins_record.RecordPluginOptions}{the RecordPluginOptions}.
#'
#' @export
ws_microphone <- function(id, parameters = NULL) {
  method <- "ws_microphone"
  callJS()
}

#' ws_spectrogram
#'
#' @param id wavesurfer object or a character of its respective element id.
#' @param fftSamples numeric. Number of FFT samples (512 by default). Number of spectral lines and height of the spectrogram will be a half of this parameter.
#' @param labels logical. Whether or not to display frequency labels on Y axis. Defaults to FALSE.
#' @param colorMap Specifies the colormap to be used when rendering the spectrogram.
#' Either a character: 'magma', 'gray', 'igray' or 'roseus', or a matrix with 256 rows and
#' 3 or 4 columns (red, green, blue and optionally alpha, with values between 0 and 1).
#' Default is NULL, the default colormap of 'wavesurfer.js'.
#' @param height a numeric. The height of the spectrogram in pixels.
#'
#' @export
ws_spectrogram <- function(
  id,
  fftSamples = 512,
  labels = FALSE,
  colorMap = NULL,
  height = 128
) {
  method <- "ws_spectrogram"
  callJS()
}

#' ws_destroy_spectrogram
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_destroy_spectrogram <- function(id) {
  method <- "ws_destroy_spectrogram"
  callJS()
}

#' ws_cursor
#'
#' Shows a vertical line and the time where the mouse hovers over the waveform
#' (the 'hover' plugin of 'wavesurfer.js').
#'
#' @param id wavesurfer object or a character of its respective element id.
#' @param showTime a logical. If TRUE displays the time next to the cursor. Defaults to TRUE.
#' @param opacity a numeric. The opacity of the line. Only used when \code{lineColor} is a hex color. Default is 1.
#' @param customShowTimeStyle a list with custom styles which are applied to the cursor time element.
#' The elements 'background-color', 'color' and 'font-size' are used.
#' @param lineColor a character. The color of the line. Default is NULL, the cursor color of the waveform.
#' @param lineWidth a numeric. The width of the line in pixels. Default is 1.
#'
#' @export
ws_cursor <- function(id, showTime = TRUE, opacity = 1, customShowTimeStyle = list('background-color' = '#000', color = '#fff', 'font-size' = '10px'),
                      lineColor = NULL, lineWidth = 1) {
  method <- "ws_cursor"
  callJS()
}

#' ws_destroy_cursor
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_destroy_cursor <- function(id) {
  method <- "ws_destroy_cursor"
  callJS()
}

#' ws_on
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param event character. The name of the event. Either an event of 'wavesurfer.js'
#' (e.g. 'ready', 'play', 'pause', 'finish', 'timeupdate', 'interaction', 'zoom') or of
#' the regions plugin (e.g. 'region-created', 'region-updated', 'region-clicked', 'region-removed').
#' @param callback JS() object. A JavaScript callback function.
#' @param replace logical. Should the current callback be replaced?
#'
#' @export
ws_on <- function(id, event, callback = htmlwidgets::JS("function() {}"), replace = FALSE) {
  method <- "ws_on"
  callJS()
}

#' ws_un
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @param event character. The name of the event.
#'
#' @export
ws_un <- function(id, event) {
  method <- "ws_un"
  callJS()
}

#' ws_un_all
#'
#' Removes all the callbacks registered with \code{\link{ws_on}}.
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_un_all <- function(id) {
  method <- "ws_un_all"
  callJS()
}

#' ws_microphone_start
#'
#' Starts recording audio with the microphone (enabling the 'record' plugin if
#' needed). Stop the recording with \code{\link{ws_microphone_stop}}.
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_microphone_start <- function(id) {
  method <- "ws_microphone_start"
  callJS()
}

#' ws_microphone_stop
#'
#' Stops recording audio with the microphone. In Shiny the recorded audio is then
#' available as \code{input$<id>_microphone}: a list with elements
#' \code{datapath} (a temporary .wav file containing the recording as 16 kHz mono 16-bit PCM),
#' \code{type} (\code{"audio/wav"}), \code{size} (in bytes), \code{duration} (in seconds),
#' \code{sample_rate} (16000), \code{channels} (1), \code{bits} (16)
#' and \code{counter} (the number of the recording).
#' While recording, \code{input$<id>_is_recording} is \code{TRUE}.
#'
#' @param id wavesurfer object or a character of its respective element id.
#'
#' @export
ws_microphone_stop <- function(id) {
  method <- "ws_microphone_stop"
  callJS()
}
