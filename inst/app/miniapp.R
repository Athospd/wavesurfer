library(shiny)
library(wavesurfer)

# the audio files which are shipped with the package
shiny::addResourcePath("wav", system.file("wav", package = "wavesurfer"))

# Define UI for application that draws a histogram
ui <- fluidPage(

  # Application title
  titlePanel("mini app"),

  wavesurferOutput("meu_ws", height = "100%")
)

# Define server logic required to draw a histogram
server <- function(input, output, session) {

  output$meu_ws <- renderWavesurfer({

    wavesurfer(
      audio = "wav/Megascops-choliba-36681.wav",
        visualization = "spectrogram",
        backgroundColor = "#EBEBEB",
        cursorColor = "#FFFFFF",
        progressColor = "#00BFC4",
        waveColor = "#F8766D"
    ) %>%
      ws_minimap(waveColor = "#F8766D", progressColor = "#00BFC4") %>%
      ws_cursor() %>%
      ws_regions()
  })

}

# Run the application
shinyApp(ui = ui, server = server)



