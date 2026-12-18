reactivity <- tour() |>
  scene("Reactivity", "This app summarises a dataset.") |>
  scene("Choose a dataset", "Pick one of three.", at = "dataset") |>
  scene("How many rows", at = "obs", side = "right") |>
  scene("The summary", at = "summary") |>
  scene("The table", "It has no box of its own.", at = "view")

test_that("play_tour() adds the steps of a tour to a movie", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4") |>
    tour_movie(reactivity) |>
    play_tour()
  expect_snapshot(movie)

  movie <- shinywood::movie("app", "tour.mp4") |>
    tour_movie(reactivity) |>
    play_tour(start = FALSE, seconds = 0, click = FALSE)
  expect_length(movie$steps, 11)
})

test_that("tour_movie() and play_tour() say what is wrong", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4")
  expect_snapshot(error = TRUE, {
    tour_movie(movie, tour())
    tour_movie(list(), reactivity)
    play_tour(movie)
    movie |> tour_movie(reactivity) |> play_tour(seconds = c(1, 2))
    movie |> tour_movie(reactivity) |> play_tour(seconds = -1)
  })
})

choose <- tour() |>
  scene("Reactivity", "This app summarises a dataset.") |>
  scene("Choose a dataset", "Pick one of three.", at = "dataset") |>
  scene("The summary", at = "summary")

test_that("play_scene() and end_tour() play a tour scene by scene", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4") |>
    tour_movie(choose) |>
    play_scene(1) |>
    play_scene("Choose a dataset", seconds = 1) |>
    shinywood::click("dataset") |>
    play_scene(3, click = FALSE) |>
    end_tour()
  expect_snapshot(movie)

  # When the app starts the tour.
  movie <- shinywood::movie("app", "tour.mp4") |>
    tour_movie(choose) |>
    play_scene(1, start = FALSE, seconds = 0)
  expect_length(movie$steps, 1)
})

test_that("play_scene() says what is wrong", {
  skip_if_not_installed("shinywood")
  movie <- shinywood::movie("app", "tour.mp4")
  twice <- tour_movie(movie, tour() |> scene("Same") |> scene("Same"))
  toured <- tour_movie(movie, choose)
  expect_snapshot(error = TRUE, {
    play_scene(toured, "Nothing")
    play_scene(twice, "Same")
    play_scene(toured, 4)
    play_scene(toured, 1.5)
    play_scene(toured, 2, start = TRUE)
    play_scene(toured, 2, seconds = -1)
    play_scene(movie, 1)
    end_tour(movie)
  })
})

test_that("shinywood does things in the app during a scene", {
  skip_if_cannot_film()
  movie <- test_movie(example_app("03_reactivity", choose)) |>
    tour_movie(choose) |>
    play_scene(1, seconds = 0.4) |>
    play_scene("Choose a dataset", seconds = 0.4) |>
    # The choices open outside of the highlighted input, above the overlay and
    # the text of the scene, which is under the input.
    shinywood::click("dataset") |>
    shinywood::click(".selectize-dropdown [data-value=cars]") |>
    shinywood::expect_text("summary", "dist") |>
    play_scene(3, seconds = 0.4) |>
    end_tour() |>
    shinywood::expect_text(
      "tour_said",
      "active TRUE, scene 1, scene 2, scene 3, active FALSE, ended done"
    )
  expect_message(shinywood::film(movie), "Filmed")
})

test_that("the film fails when a step closes the tour during a scene", {
  skip_if_cannot_film()
  movie <- test_movie(example_app("03_reactivity", choose), timeout = 2) |>
    tour_movie(choose) |>
    play_scene(1, seconds = 0.2) |>
    shinywood::press("Escape") |>
    play_scene(2)
  expect_error(
    suppressMessages(shinywood::film(movie)),
    'The tour \\"tour\\" is not showing',
    fixed = TRUE
  )
})

test_that("shinywood films a tour, and the app knows what it does", {
  skip_if_cannot_film()
  movie <- test_movie(example_app("03_reactivity", reactivity)) |>
    tour_movie(reactivity) |>
    play_tour(seconds = 0.4) |>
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
    tour_movie(tabsets) |>
    play_tour(seconds = 0.4, click = FALSE) |>
    shinywood::expect_text("tour_said", "ended done")
  expect_message(shinywood::film(movie), "Filmed")
})

test_that("the film fails when a scene cannot show", {
  skip_if_cannot_film()
  broken <- tour() |>
    scene("Fine", at = "dataset") |>
    scene("Not there", at = "nothing")
  movie <- test_movie(example_app("03_reactivity", broken), timeout = 12) |>
    tour_movie(broken) |>
    play_tour(seconds = 0.2)
  expect_error(
    suppressMessages(shinywood::film(movie)),
    'Scene 2 of \\\\"tour\\\\": Nothing matches \\\\"nothing\\\\"'
  )
})

test_that("the film fails when the app does not have the tour", {
  skip_if_cannot_film()
  app <- system.file("examples-shiny", "03_reactivity", package = "shiny")
  movie <- test_movie(app) |> tour_movie(reactivity) |> play_tour()
  expect_error(
    suppressMessages(shinywood::film(movie)),
    "trailer is not defined"
  )

  other <- tour("other") |> scene("Elsewhere")
  movie <- test_movie(example_app("03_reactivity", reactivity)) |>
    tour_movie(other) |>
    play_tour()
  expect_error(
    suppressMessages(shinywood::film(movie)),
    'There is no tour "other" in the page'
  )
})
