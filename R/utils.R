.onLoad <- function(libname, pkgname) {
  # regions sent from the browser as JSON: an array of regions or a single region
  shiny::registerInputHandler("regionsDF", function(data, ...) {
    empty <- data.frame(start = numeric(0), end = numeric(0))
    if(is.null(data) || !nzchar(data)) {
      return(empty)
    }
    data <- jsonlite::fromJSON(data)
    if(length(data) == 0) {
      return(empty)
    }
    as.data.frame(data, stringsAsFactors = FALSE)
  }, force = TRUE)
  # audio recorded with the microphone (record plugin), sent base64 encoded:
  # write it to a temporary file and return its details, like shiny::fileInput
  shiny::registerInputHandler("wsRecording", function(data, ...) {
    if(is.null(data) || is.null(data$data) || !nzchar(data$data)) {
      return(NULL)
    }
    type <- if(is.null(data$type)) "" else data$type
    ext <- sub(";.*$", "", sub("^.*/", "", type))
    ext <- switch(ext, "x-wav" = "wav", "mpeg" = "mp3", "x-m4a" = "m4a", ext)
    if(!nzchar(ext)) ext <- "webm"
    datapath <- tempfile(pattern = "recording-", fileext = paste0(".", ext))
    writeBin(jsonlite::base64_dec(data$data), datapath)
    list(datapath = datapath,
         type = type,
         size = data$size,
         duration = data$duration,
         sample_rate = data$sample_rate,
         channels = data$channels,
         bits = data$bits,
         counter = data$counter)
  }, force = TRUE)
}

callJS <- function() {
  message <- Filter(function(x) !is.symbol(x), as.list(parent.frame(1)))
  session <- shiny::getDefaultReactiveDomain()
  if (methods::is(message$id, "wavesurfer")) {
    widget <- message$id
    message$id <- NULL
    widget$x$api <- c(widget$x$api, list(message))
    return(widget)
  } else if (is.character(message$id)) {
    method <- paste0("wavesurfer:", message$method)
    session$sendCustomMessage(method, message)
    return(message$id)
  } else {
    stop("The `id` argument must be either a wavesurfer htmlwidget or an ID of a wavesurfer htmlwidget.", call. = FALSE)
  }
}

# Prepare a data.frame of annotations to be sent to the browser.
# Expected columns: "audio_id", "region_id", "start", "end", "label" and
# optionally "color".
prepare_annotations <- function(annotations, color = NULL) {
  if(is.null(annotations)) {
    return(NULL)
  }
  annotations <- as.data.frame(annotations, stringsAsFactors = FALSE)
  if(!all(c("start", "end") %in% names(annotations))) {
    stop("`annotations` must have the columns 'start' and 'end'.", call. = FALSE)
  }
  for(column in c("audio_id", "region_id", "label")) {
    if(!column %in% names(annotations)) {
      annotations[[column]] <- rep(NA_character_, nrow(annotations))
    }
    annotations[[column]] <- as.character(annotations[[column]])
  }
  if(!is.null(color)) {
    annotations$color <- rep_len(color, nrow(annotations))
  }
  annotations
}
