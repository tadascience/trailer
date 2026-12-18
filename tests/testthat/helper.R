skip_if_cannot_film <- function() {
  skip_on_cran()
  skip_if_not_installed("shinywood")
  skip_if_not_installed("pkgload")
  skip_if(is.null(suppressMessages(chromote::find_chrome())), "No Chrome")
  skip_if(
    !rlang::is_installed("av") && !nzchar(Sys.which("ffmpeg")),
    "No encoder"
  )
}

# The source of trailer when it is not installed, as with devtools::test().
source_path <- function() {
  path <- normalizePath(test_path("..", ".."), mustWork = FALSE)
  if (file.exists(file.path(path, "DESCRIPTION"))) path
}

# One of the example apps of shiny, with a tour, and what its inputs said in an
# output, "tour_said".
example_app <- function(example, tour) {
  source <- source_path()
  \() {
    if (is.null(source)) {
      library(trailer)
    } else {
      pkgload::load_all(source, quiet = TRUE, export_all = FALSE)
    }
    # As a script would be: the packages that it attaches are then found, whatever the
    # environment of this function is in the process of the app.
    app <- new.env(parent = globalenv())
    sys.source(
      system.file("examples-shiny", example, "app.R", package = "shiny"),
      envir = app,
      toplevel.env = app
    )
    id <- tour$id
    ui <- htmltools::tagList(
      app$ui,
      use_tour(tour),
      shiny::textOutput("tour_said")
    )
    server <- function(input, output, session) {
      app$server(input, output)
      said <- shiny::reactiveVal(character())
      say <- function(...) said(c(said(), paste0(...)))
      shiny::observeEvent(input[[paste0(id, "_active")]], {
        say("active ", input[[paste0(id, "_active")]])
      })
      shiny::observeEvent(input[[paste0(id, "_scene")]], {
        say("scene ", input[[paste0(id, "_scene")]])
      })
      shiny::observeEvent(input[[paste0(id, "_ended")]], {
        say("ended ", input[[paste0(id, "_ended")]])
      })
      output$tour_said <- shiny::renderText(paste(said(), collapse = ", "))
    }
    shiny::shinyApp(ui, server)
  }
}

# A small and quick movie, in a folder that the test removes.
test_movie <- function(app, timeout = 5, env = parent.frame()) {
  folder <- withr::local_tempdir(.local_envir = env)
  shinywood::movie(
    app,
    file.path(folder, "test.mp4"),
    width = 1000,
    height = 700,
    scale = 0.5,
    fps = 5,
    timeout = timeout
  )
}
