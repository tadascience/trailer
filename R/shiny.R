#' Show a tour in a Shiny app
#'
#' `use_tour()` goes in the UI of the app: it brings what shows tours, and the tour
#' itself. `start_tour()` and `stop_tour()` start and stop it from the server, and
#' `tour_button()` is a button that starts it.
#'
#' @section Inputs:
#' The server knows what the tour does from three inputs, named after its id. For a
#' tour with the id `"tour"`:
#' * `input$tour_active`: `TRUE` while it shows, and `FALSE` when it ended,
#' * `input$tour_scene`: the number of the scene that shows,
#' * `input$tour_ended`: how it ended, `"done"` when the last scene was read, or
#'   `"closed"` when the viewer closed it before that. It is an event: observers
#'   run each time a tour ends, also when it ends the same way twice.
#'
#' Use them to put the app back as it was after a tour, or to show the tour only
#' once.
#'
#' @param tour A [tour()]. For `start_tour()` and `stop_tour()`, also its id: the
#'   tour has to be in the UI then, with `use_tour()`.
#' @param start Whether to start the tour when the page loads.
#' @param session The Shiny session.
#'
#' @return `use_tour()` returns HTML to put in the UI. `start_tour()` and
#'   `stop_tour()` return nothing.
#' @export
#' @examples
#' library(shiny)
#'
#' guide <- tour() |>
#'   scene("Welcome", "This app tells you hello.") |>
#'   scene("Your name", "Type it here.", at = "name")
#'
#' ui <- fluidPage(
#'   use_tour(guide),
#'   textInput("name", "Name"),
#'   tour_button(guide)
#' )
#'
#' server <- function(input, output, session) {
#'   observeEvent(input$tour_ended, {
#'     message("The tour ended: ", input$tour_ended)
#'   })
#' }
#'
#' if (interactive()) shinyApp(ui, server)
use_tour <- function(tour, start = FALSE) {
  check_tour(tour)
  check_flag(start)
  htmltools::tagList(
    trailer_dependency(),
    htmltools::tags$script(
      type = "application/json",
      `data-trailer-tour` = tour$id,
      `data-trailer-start` = if (start) "true",
      htmltools::HTML(escape_script(tour_json(tour)))
    )
  )
}

#' @rdname use_tour
#' @param label The label of the button.
#' @param ... Other arguments of [shiny::actionButton()], such as `class` or `icon`.
#'   Its id is the id of the tour, followed by `_button`.
#' @export
tour_button <- function(tour, label = "Take the tour", ...) {
  id <- if (is.character(tour)) tour else tour$id
  check_id(id, arg = "tour")
  button <- shiny::actionButton(paste0(id, "_button"), label, ...)
  htmltools::tagAppendAttributes(button, `data-trailer-start` = id)
}

#' @rdname use_tour
#' @export
start_tour <- function(tour, session = shiny::getDefaultReactiveDomain()) {
  message <- if (is.character(tour)) {
    check_id(tour)
    list(id = tour)
  } else {
    check_tour(tour)
    list(id = tour$id, tour = tour_data(tour))
  }
  check_session(session)
  session$sendCustomMessage("trailer-start", message)
  invisible()
}

#' @rdname use_tour
#' @export
stop_tour <- function(tour, session = shiny::getDefaultReactiveDomain()) {
  id <- if (is.character(tour)) tour else tour$id
  check_id(id, arg = "tour")
  check_session(session)
  session$sendCustomMessage("trailer-stop", list(id = id))
  invisible()
}

check_session <- function(session, call = rlang::caller_env()) {
  if (is.null(session)) {
    cli::cli_abort("There is no Shiny session.", call = call)
  }
}

trailer_dependency <- function() {
  htmltools::htmlDependency(
    name = "trailer",
    version = as.character(utils::packageVersion("trailer")),
    src = "www",
    package = "trailer",
    script = c("driver.js.iife.js", "trailer.js"),
    stylesheet = c("driver.css", "trailer.css"),
    all_files = FALSE
  )
}

# What the page needs, with names as driver.js has them.
tour_data <- function(tour) {
  list(
    id = tour$id,
    nextBtnText = tour$next_label,
    prevBtnText = tour$previous_label,
    doneBtnText = tour$done_label,
    showProgress = tour$progress,
    scenes = lapply(tour$scenes, \(scene) {
      scene[!vapply(scene, is.null, NA)]
    })
  )
}

tour_json <- function(tour) {
  as.character(jsonlite::toJSON(
    tour_data(tour),
    auto_unbox = TRUE,
    null = "null"
  ))
}

# In a script element, "</script>" would end it.
escape_script <- function(json) {
  gsub("<", "\\u003c", json, fixed = TRUE)
}
