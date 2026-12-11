library(shiny)
library(wavesurfer)

# Annotate the audio files which are shipped with the package.
# The annotations are saved as .rds files in a temporary folder.
# See ?annotator_app; the source code of the app is in the function annotator_app.
annotator_app(
  wavs_folder = system.file("wav", package = "wavesurfer"),
  annotations_folder = file.path(tempdir(), "wavesurfer-annotations")
)
