# trailer

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/tadascience/trailer/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tadascience/trailer/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

Guided tours of Shiny apps, written in R with pipes.

A tour is a series of scenes: a title, a text, and what to point at, with the tab
to open first. It is written in R, and it is data: print it, count its scenes, check
them in tests. The app shows it with [driver.js](https://driverjs.com), knows when it
starts, which scene shows and how it ends, and
[shinywood](https://github.com/tadascience/shinywood) films it.

## Installation

```r
# install.packages("pak")
pak::pak("tadascience/trailer")
```

## Write a tour

```r
library(trailer)

guide <- tour() |>
  scene("Reactivity", "This app summarises a dataset, and follows what you choose.") |>
  scene("Choose a dataset", "Pick one of three datasets.", at = "dataset") |>
  scene("How many rows", "The table shows this many.", at = "obs", side = "right") |>
  scene("The summary", "It changes with the dataset.", at = "summary") |>
  scene("The table", "The first rows.", at = "view")

guide
#> <tour> tour, 5 scenes
#> 1. Reactivity
#> 2. Choose a dataset (at dataset)
#> 3. How many rows (at obs)
#> 4. The summary (at summary)
#> 5. The table (at view)
```

`at` is the id of an element, such as an input or an output, or a CSS selector.
Without it, the scene is in the middle of the page. A scene can open a tab first,
with `tab = "Plot"`, or `tab = c(tabs = "Plot")` for the tab `"Plot"` of the set
of tabs with the id `"tabs"`. It waits for its element to be there and visible.

`length(guide)` counts the scenes, and `as.data.frame(guide)` has one row for each.

## Show it in the app

`use_tour()` goes in the UI. The tour starts from a button, `tour_button()`, from the
server with `start_tour()`, or as the page loads with `use_tour(guide, start = TRUE)`:

```r
library(shiny)

ui <- fluidPage(
  use_tour(guide),
  tour_button(guide),
  ...
)

server <- function(input, output, session) {
  observeEvent(input$tour_ended, {
    # "done", or "closed" before the last scene.
  })
}
```

The server knows what the tour does from three inputs named after its id:
`input$tour_active`, `input$tour_scene` and `input$tour_ended`.

## Film it

`tour_movie()` gives a movie of shinywood its tour, and `play_tour()` plays all of it: it
starts the tour, stays on each scene for as long as it takes to read, and clicks on
*Next*. The film fails when a scene does not show.

```r
library(shinywood)

movie(app, "tour.mp4") |>
  tour_movie(guide) |>
  play_tour() |>
  film()
```

To do things in the app during the tour, play it scene by scene with `play_scene()`,
with steps of shinywood in between, and end it with `end_tour()`:

```r
movie(app, "tour.mp4") |>
  tour_movie(guide) |>
  play_scene(1) |>
  play_scene("Choose a dataset") |>
  click("dataset") |>
  click("[data-value=cars]") |>
  play_scene("How many rows") |>
  click("obs") |>
  type("5", replace = TRUE) |>
  play_scene(4) |>
  play_scene(5) |>
  end_tour() |>
  film()
```

Each scene first checks that the one before still shows. What inputs open outside of
their own box, such as the choices of `selectInput()`, shows above the dimmed page and
the text of the scene, as a menu would, so it can be clicked during a scene.

## License

MIT. trailer bundles driver.js, by Kamran Ahmed, also under the MIT license.
