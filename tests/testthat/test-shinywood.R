reactivity <- tour() |>
  scene("Reactivity", "This app summarises a dataset.") |>
  scene("Choose a dataset", "Pick one of three.", at = "dataset") |>
  scene("How many rows", at = "obs", side = "right") |>
  scene("The summary", at = "summary") |>
  scene("The table", "It has no box of its own.", at = "view")

test_that("play_tour() adds the steps of a tour to a movie", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4") |>
    play_tour(reactivity)
  expect_snapshot(movie)

  movie <- shinywood::movie("app", "tour.mp4") |>
    play_tour(reactivity, start = FALSE, seconds = 0, click = FALSE)
  expect_length(movie$steps, 11)
})

test_that("play_tour() says what is wrong", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4")
  expect_snapshot(error = TRUE, {
    play_tour(movie, tour())
    play_tour(movie, reactivity, seconds = c(1, 2))
    play_tour(movie, reactivity, seconds = -1)
  })
})

test_that("shinywood films a tour, and the app knows what it does", {
  skip_if_cannot_film()
  movie <- test_movie(example_app("03_reactivity", reactivity)) |>
    play_tour(reactivity, seconds = 0.4) |>
    shinywood::expect_text(
      "tour_said",
      paste(
        "active TRUE, scene 1, scene 2, scene 3, scene 4, scene 5,",
        "active FALSE, ended done"
      )
    )
  expect_message(path <- shinywood::film(movie), "Filmed")
  expect_true(file.exists(path))
})

test_that("scenes open tabs, also in tabs without an id", {
  skip_if_cannot_film()
  tabsets <- tour() |>
    scene("The distribution", at = "dist") |>
    scene("Its summary", at = "summary", tab = "Summary") |>
    scene("Some numbers", at = "table", tab = "Table") |>
    scene("A plot", at = "plot", tab = "Plot")
  movie <- test_movie(example_app("06_tabsets", tabsets)) |>
    play_tour(tabsets, seconds = 0.4, click = FALSE) |>
    shinywood::expect_text("tour_said", "ended done")
  expect_message(shinywood::film(movie), "Filmed")
})

test_that("the film fails when a scene cannot show", {
  skip_if_cannot_film()
  broken <- tour() |>
    scene("Fine", at = "dataset") |>
    scene("Not there", at = "nothing")
  movie <- test_movie(example_app("03_reactivity", broken), timeout = 12) |>
    play_tour(broken, seconds = 0.2)
  expect_error(
    suppressMessages(shinywood::film(movie)),
    'Scene 2 of \\\\"tour\\\\": Nothing matches \\\\"nothing\\\\"'
  )
})

test_that("the film fails when the app does not have the tour", {
  skip_if_cannot_film()
  app <- system.file("examples-shiny", "03_reactivity", package = "shiny")
  movie <- test_movie(app) |> play_tour(reactivity)
  expect_error(
    suppressMessages(shinywood::film(movie)),
    "trailer is not defined"
  )

  other <- tour("other") |> scene("Elsewhere")
  movie <- test_movie(example_app("03_reactivity", reactivity)) |>
    play_tour(other)
  expect_error(
    suppressMessages(shinywood::film(movie)),
    'There is no tour "other" in the page'
  )
})
