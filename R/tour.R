#' Write a guided tour
#'
#' `tour()` starts a guided tour of a Shiny app. Add scenes to it with a pipe and
#' [scene()], show it in the app with [use_tour()], and film it with
#' [play_tour()].
#'
#' A tour is data: print it, count its scenes with `length()`, or get them as a
#' data frame with `as.data.frame()`, for example to check them in tests.
#'
#' @param id The id of the tour. Its inputs are named after it: see [use_tour()].
#'   In a module, use `ns("tour")`.
#' @param next_label,previous_label,done_label The labels of the buttons.
#' @param progress Whether to show where the tour is, such as "2 of 5".
#'
#' @return A tour, to add scenes to.
#' @export
#' @examples
#' tour() |>
#'   scene("Reactivity", "This app summarises a dataset.") |>
#'   scene("Choose", "Pick one of three datasets.", at = "dataset") |>
#'   scene("The summary", "It follows what you choose.", at = "summary")
tour <- function(
  id = "tour",
  next_label = "Next",
  previous_label = "Previous",
  done_label = "Done",
  progress = TRUE
) {
  check_id(id)
  check_string(next_label)
  check_string(previous_label)
  check_string(done_label)
  check_flag(progress)
  structure(
    list(
      id = id,
      next_label = next_label,
      previous_label = previous_label,
      done_label = done_label,
      progress = progress,
      scenes = list()
    ),
    class = "trailer_tour"
  )
}

#' Add a scene to a tour
#'
#' A scene shows a title and a text, next to an element of the app or in the middle
#' of the page. Before it shows, it can open a tab, and it waits for its element to
#' be there and visible.
#'
#' @param tour A [tour()].
#' @param title The title of the scene.
#' @param text What it says. Markdown is not used: this is plain text.
#' @param at What to point at: the id of an element, or a CSS selector, such as
#'   `"#history"` or `"[data-value=cars]"`. When an element has that id, it is the
#'   one, and else the first element that matches the selector. An input is shown
#'   with its label. By default, the scene is in the middle of the page.
#' @param tab A tab to open first: its value, such as `"Plot"`, or, when several
#'   sets of tabs have a tab with this value, a named value, with the id of the
#'   set of tabs as its name, such as `c(tabs = "Plot")`.
#' @param side Where the text goes, next to the element: `"top"`, `"right"`,
#'   `"bottom"` or `"left"`. By default, where there is room.
#'
#' @return The tour, with one more scene.
#' @export
#' @examples
#' tour() |>
#'   scene("Welcome", "What this app does.") |>
#'   scene("Run", "Runs the model.", at = "go", side = "right") |>
#'   scene("The result", "The plot of the model.", at = "plot", tab = "Plot")
scene <- function(
  tour,
  title,
  text = NULL,
  at = NULL,
  tab = NULL,
  side = NULL
) {
  check_tour(tour)
  check_string(title)
  check_string(text, null = TRUE)
  check_string(at, null = TRUE)
  check_tab(tab)
  if (!is.null(side)) {
    side <- rlang::arg_match(side, c("top", "right", "bottom", "left"))
  }
  scene <- list(
    title = title,
    text = text,
    at = at,
    tab = if (!is.null(tab)) unname(tab),
    tabs = if (!is.null(tab)) names(tab),
    side = side
  )
  tour$scenes <- c(tour$scenes, list(scene))
  tour
}

#' @export
length.trailer_tour <- function(x) {
  length(x$scenes)
}

#' @export
as.data.frame.trailer_tour <- function(x, ...) {
  column <- function(name) {
    vapply(x$scenes, \(scene) scene[[name]] %||% NA_character_, "")
  }
  data.frame(
    title = column("title"),
    text = column("text"),
    at = column("at"),
    tab = column("tab"),
    tabs = column("tabs"),
    side = column("side"),
    seconds = reading_time(x),
    stringsAsFactors = FALSE
  )
}

#' @export
print.trailer_tour <- function(x, ...) {
  n <- length(x)
  cli::cat_line(
    "<tour> ",
    x$id,
    ", ",
    n,
    if (n == 1) " scene" else " scenes"
  )
  for (i in seq_len(n)) {
    scene <- x$scenes[[i]]
    where <- c(
      if (!is.null(scene$tab)) {
        paste0(
          "tab ",
          if (!is.null(scene$tabs)) paste0(scene$tabs, "/"),
          scene$tab
        )
      },
      if (!is.null(scene$at)) paste0("at ", scene$at)
    )
    cli::cat_line(
      format(i, width = nchar(n)),
      ". ",
      scene$title,
      if (length(where) > 0) paste0(" (", paste(where, collapse = ", "), ")")
    )
  }
  invisible(x)
}

#' How long a scene takes to read
#'
#' The time to read the title and the text of each scene, at about 200 words a
#' minute, and two seconds at least. [play_tour()] stays that long on each scene.
#'
#' @param tour A [tour()].
#' @param words_per_minute How fast the viewer reads.
#' @param min The shortest time, in seconds.
#' @return The seconds of each scene, a numeric vector.
#' @export
#' @examples
#' tour() |>
#'   scene("Welcome", "What this app does.") |>
#'   reading_time()
reading_time <- function(tour, words_per_minute = 200, min = 2) {
  check_tour(tour)
  check_number(words_per_minute, above = 0)
  check_number(min)
  words <- vapply(
    tour$scenes,
    \(scene) {
      text <- paste(scene$title, scene$text %||% "")
      length(strsplit(trimws(text), "\\s+")[[1]])
    },
    1
  )
  pmax(min, round(1 + words / words_per_minute * 60, 1))
}
