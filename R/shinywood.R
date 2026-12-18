#' Film a tour with shinywood
#'
#' `play_tour()` adds the steps of a tour to a movie of the
#' [shinywood](https://github.com/tadascience/shinywood) package: it starts the
#' tour, stays on each scene for as long as it takes to read, and clicks the button
#' to go to the next one, until the tour is done. The movie fails when a scene does
#' not show, for example when the element that it points at is not in the app.
#'
#' The app has to have the tour in its UI, with [use_tour()]. Without it, the
#' movie fails as it starts.
#'
#' @param movie A movie, from `shinywood::movie()`.
#' @param tour A [tour()].
#' @param start Whether to start the tour. Use `FALSE` when the app starts it by
#'   itself, or when an earlier step does, such as a click on [tour_button()].
#' @param seconds How long to stay on each scene: one number, one for each scene,
#'   or `NULL` for the time it takes to read it, from [reading_time()].
#' @param click Whether to click on the buttons of the tour with the pointer. With
#'   `FALSE`, the tour goes to the next scene without it.
#'
#' @return The movie, with the steps of the tour.
#' @export
#' @examples
#' guide <- tour() |>
#'   scene("Reactivity", "This app summarises a dataset.") |>
#'   scene("Choose", "Pick one of three datasets.", at = "dataset")
#'
#' if (requireNamespace("shinywood", quietly = TRUE)) {
#'   shinywood::movie("app", "tour.mp4") |>
#'     play_tour(guide)
#' }
play_tour <- function(movie, tour, start = TRUE, seconds = NULL, click = TRUE) {
  rlang::check_installed("shinywood", "to film a tour.")
  check_tour(tour)
  check_flag(start)
  check_flag(click)
  n <- length(tour)
  if (n == 0) {
    cli::cli_abort("{.arg tour} has no scenes.")
  }
  seconds <- seconds %||% reading_time(tour)
  if (
    !is.numeric(seconds) ||
      !length(seconds) %in% c(1, n) ||
      any(!is.finite(seconds) | seconds < 0)
  ) {
    cli::cli_abort(
      "{.arg seconds} must be one number, or {n} (one for each scene)."
    )
  }
  seconds <- rep_len(seconds, n)
  # Ids are checked, so they can be in the code, which is then the name of the step.
  id <- encodeString(tour$id, quote = '"')

  if (start) {
    movie <- shinywood::run_js(
      movie,
      paste0("trailer.start(", id, ", { strict: true })")
    )
  }
  for (i in seq_len(n)) {
    movie <- movie |>
      shinywood::expect_js(paste0("trailer.showing(", id, ", ", i, ")"))
    if (seconds[[i]] > 0) {
      movie <- shinywood::pause(movie, seconds[[i]])
    }
    movie <- if (click) {
      shinywood::click(movie, ".driver-popover-next-btn")
    } else {
      shinywood::run_js(
        movie,
        "document.querySelector('.driver-popover-next-btn').click()"
      )
    }
  }
  shinywood::expect_js(movie, paste0("!trailer.state(", id, ").active"))
}
