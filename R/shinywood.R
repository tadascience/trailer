#' Film a tour with shinywood
#'
#' These functions add the steps of a tour to a movie of the
#' [shinywood](https://github.com/tadascience/shinywood) package. The movie fails
#' when a scene does not show, for example when the element that it points at is not
#' in the app.
#'
#' * `tour_movie()` gives the movie its tour, which the next steps play. It adds no
#'   step itself.
#' * `play_tour()` plays all of the tour: it starts it, stays on each scene for as
#'   long as it takes to read, and clicks the button to go to the next one, until
#'   the tour is done.
#' * `play_scene()` plays one scene, so that steps of shinywood, such as `click()` or
#'   `type()`, can do things in the app while it shows. The first scene starts the
#'   tour. The next ones check that the scene before still shows, and click on its
#'   button to go on.
#' * `end_tour()` clicks on the button of the last scene, and checks that the tour
#'   ended.
#'
#' The app has to have the tour in its UI, with [use_tour()]. Without it, the
#' movie fails as it starts.
#'
#' What inputs open outside of their own box, such as the choices of a selectize
#' input or a menu, shows above the overlay of the tour and the text of the scene,
#' so that it can be clicked during a scene.
#'
#' @param movie A movie, from `shinywood::movie()`. For the functions that play, one
#'   that has a tour, from `tour_movie()`.
#' @param tour A [tour()].
#' @param start Whether to start the tour. Use `FALSE` when the app starts it by
#'   itself, or when an earlier step does, such as a click on [tour_button()]. For
#'   `play_scene()`, it can only be `TRUE` for the first scene, which is the
#'   default.
#' @param seconds How long to stay on a scene before the next step, `NULL` for the
#'   time it takes to read it, from [reading_time()]. For `play_tour()`, one number,
#'   or one for each scene.
#' @param click Whether to click on the buttons of the tour with the pointer. With
#'   `FALSE`, the tour goes to the next scene without it.
#'
#' @return The movie. For the functions that play, with the steps of the tour.
#' @export
#' @examples
#' guide <- tour() |>
#'   scene("Reactivity", "This app summarises a dataset.") |>
#'   scene("Choose", "Pick one of three datasets.", at = "dataset") |>
#'   scene("The summary", "It follows what you choose.", at = "summary")
#'
#' if (requireNamespace("shinywood", quietly = TRUE)) {
#'   library(shinywood)
#'
#'   # All of the tour.
#'   movie("app", "tour.mp4") |>
#'     tour_movie(guide) |>
#'     play_tour()
#'
#'   # Scene by scene, with steps of shinywood during a scene.
#'   movie("app", "tour.mp4") |>
#'     tour_movie(guide) |>
#'     play_scene(1) |>
#'     play_scene("Choose") |>
#'     click("dataset") |>
#'     click("[data-value=cars]") |>
#'     play_scene(3) |>
#'     end_tour()
#' }
tour_movie <- function(movie, tour) {
  check_shinywood()
  check_movie(movie)
  check_tour(tour)
  check_scenes(tour)
  attr(movie, "trailer_tour") <- tour
  movie
}

#' @rdname tour_movie
#' @export
play_tour <- function(movie, start = TRUE, seconds = NULL, click = TRUE) {
  tour <- movie_tour(movie)
  check_flag(start)
  check_flag(click)
  n <- length(tour)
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
  id <- js_id(tour)

  if (start) {
    movie <- begin(movie, id)
  }
  for (i in seq_len(n)) {
    movie <- movie |>
      shows(id, i, seconds[[i]]) |>
      press_next(click)
  }
  ended(movie, id)
}

#' @rdname tour_movie
#' @param scene The scene to play: its number, or its title.
#' @export
play_scene <- function(
  movie,
  scene,
  seconds = NULL,
  start = NULL,
  click = TRUE
) {
  tour <- movie_tour(movie)
  i <- scene_number(tour, scene)
  seconds <- seconds %||% reading_time(tour)[[i]]
  check_number(seconds)
  if (seconds < 0) {
    cli::cli_abort("{.arg seconds} must be 0 or more, not {seconds}.")
  }
  start <- start %||% (i == 1)
  check_flag(start)
  check_flag(click)
  if (start && i != 1) {
    cli::cli_abort(c(
      "A tour starts with its first scene, not scene {i}.",
      i = "Use {.code start = FALSE} when the tour already shows."
    ))
  }
  id <- js_id(tour)

  if (start) {
    movie <- begin(movie, id)
  } else if (i > 1) {
    # The steps since the scene before may have closed the tour, or moved it.
    movie <- movie |>
      shows(id, i - 1) |>
      press_next(click)
  }
  shows(movie, id, i, seconds)
}

#' @rdname tour_movie
#' @export
end_tour <- function(movie, click = TRUE) {
  tour <- movie_tour(movie)
  check_flag(click)
  id <- js_id(tour)
  movie |>
    shows(id, length(tour)) |>
    press_next(click) |>
    ended(id)
}

check_movie <- function(movie, call = rlang::caller_env()) {
  if (!inherits(movie, "shinywood_movie")) {
    cli::cli_abort(
      "{.arg movie} must be a movie from {.fn shinywood::movie}, not {.obj_type_friendly {movie}}.",
      call = call
    )
  }
}

# The tour that tour_movie() gave to the movie.
movie_tour <- function(movie, call = rlang::caller_env()) {
  check_shinywood(call = call)
  check_movie(movie, call = call)
  tour <- attr(movie, "trailer_tour")
  if (is.null(tour)) {
    cli::cli_abort(
      c(
        "This movie has no tour.",
        i = "Give it one with {.code tour_movie(guide)} first."
      ),
      call = call
    )
  }
  tour
}

check_shinywood <- function(call = rlang::caller_env()) {
  rlang::check_installed("shinywood", "to film a tour.", call = call)
}

check_scenes <- function(tour, call = rlang::caller_env()) {
  n <- length(tour)
  if (n == 0) {
    cli::cli_abort("{.arg tour} has no scenes.", call = call)
  }
  n
}

scene_number <- function(
  tour,
  scene,
  arg = rlang::caller_arg(scene),
  call = rlang::caller_env()
) {
  n <- length(tour)
  if (rlang::is_string(scene) && !is.na(scene)) {
    titles <- vapply(tour$scenes, \(x) x$title, "")
    found <- which(titles == scene)
    if (length(found) == 0) {
      cli::cli_abort(
        "{.arg {arg}} must be the title of a scene, and no scene is {.val {scene}}.",
        call = call
      )
    }
    if (length(found) > 1) {
      cli::cli_abort(
        c(
          "Scenes {found} have the title {.val {scene}}.",
          i = "Use the number of the scene."
        ),
        call = call
      )
    }
    return(found)
  }
  if (
    !rlang::is_scalar_integerish(scene, finite = TRUE) || scene < 1 || scene > n
  ) {
    cli::cli_abort(
      "{.arg {arg}} must be the number of a scene, from 1 to {n}, or its title.",
      call = call
    )
  }
  as.integer(scene)
}

# Ids are checked, so they can be in the code, which is then the name of the step.
js_id <- function(tour) {
  encodeString(tour$id, quote = '"')
}

begin <- function(movie, id) {
  shinywood::run_js(movie, paste0("trailer.start(", id, ", { strict: true })"))
}

shows <- function(movie, id, i, seconds = 0) {
  movie <- shinywood::expect_js(
    movie,
    paste0("trailer.showing(", id, ", ", i, ")")
  )
  if (seconds > 0) {
    movie <- shinywood::pause(movie, seconds)
  }
  movie
}

press_next <- function(movie, click) {
  if (click) {
    shinywood::click(movie, ".driver-popover-next-btn")
  } else {
    shinywood::run_js(
      movie,
      "document.querySelector('.driver-popover-next-btn').click()"
    )
  }
}

ended <- function(movie, id) {
  shinywood::expect_js(movie, paste0("!trailer.state(", id, ").active"))
}
