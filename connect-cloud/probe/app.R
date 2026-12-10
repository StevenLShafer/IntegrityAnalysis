# Connect Cloud session probe (trial only; not part of IntegrityAnalysis).
#
# A tiny Shiny app that deploys in about a minute (shiny only), used to
# answer the trial's questions quickly:
#   - Does a redeploy drop a live session?   Bump PROBE_BUILD and push.
#   - How long does an idle session survive? Leave a tab open, untouched.
#   - Does session$allowReconnect(TRUE) work? Open with ?reconnect=1.
#   - Does the address bar show the app's URL? Click "Push ?trial=1".
#
# Every server reply shows the build and the R process id, so a session
# that silently moved to a new process is visible as a changed PID.
# Nothing ticks on its own, so an untouched tab is genuinely idle
# (add ?tick=1 for a once-a-second server heartbeat instead).

PROBE_BUILD <- "10"   # change this line to force a redeploy

library(shiny)

started <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

ui <- fluidPage(
  tags$head(tags$script(HTML("
    $(document).on('shiny:connected', function() {
      $('#client_state').text('connected ' + new Date().toISOString());
    });
    $(document).on('shiny:disconnected', function() {
      $('#client_state').text('DISCONNECTED ' + new Date().toISOString());
    });
    $(document).on('shiny:reconnecting', function() {
      $('#client_state').text('reconnecting ' + new Date().toISOString());
    });
    function showUrl() { $('#client_url').text(window.location.href +
      '  (top window: ' + (window.top === window.self ? 'yes' : 'NO, in a frame') + ')'); }
    $(document).ready(showUrl);
    $(window).on('popstate', showUrl);
    Shiny.addCustomMessageHandler('showUrl', function(x) { showUrl(); });
  "))),
  h3("Connect Cloud session probe"),
  p("Client state: ", tags$code(id = "client_state", "loading")),
  p("Page URL: ", tags$code(id = "client_url", "")),
  verbatimTextOutput("server_info"),
  actionButton("ping", "Ping server"),
  actionButton("push_qs", "Push ?trial=1"),
  verbatimTextOutput("ping_out")
)

server <- function(input, output, session) {
  qs <- parseQueryString(isolate(session$clientData$url_search))
  if (identical(qs$reconnect, "1")) session$allowReconnect(TRUE)
  session_start <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  pings <- 0L

  output$server_info <- renderText({
    if (identical(qs$tick, "1")) invalidateLater(1000)
    paste0(
      "build:          ", PROBE_BUILD, "\n",
      "R pid:          ", Sys.getpid(), "\n",
      "process start:  ", started, "\n",
      "session start:  ", session_start, "\n",
      "allowReconnect: ", identical(qs$reconnect, "1"), "\n",
      "server now:     ", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    )
  })

  output$ping_out <- renderText({
    input$ping
    pings <<- pings + 1L
    paste0("ping ", pings - 1L, " answered by build ", PROBE_BUILD,
           ", pid ", Sys.getpid(), " at ",
           format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  })

  observeEvent(input$push_qs, {
    updateQueryString("?trial=1", mode = "push")
    session$sendCustomMessage("showUrl", list())
  })
}

shinyApp(ui, server)
