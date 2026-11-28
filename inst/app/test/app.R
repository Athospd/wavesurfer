library(shiny)
library(wavesurfer)

# the audio files which are shipped with the package
shiny::addResourcePath("wav", system.file("wav", package = "wavesurfer"))

ui <- fluidPage(
    wavesurferOutput("ws")
)

server <- function(input, output) {

    output$ws <- renderWavesurfer({
        wavesurfer("wav/Megascops-choliba-36681.wav", waveColor = "#44dd55")
    })
}

# Run the application
shinyApp(ui = ui, server = server)
