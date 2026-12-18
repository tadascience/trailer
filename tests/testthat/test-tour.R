test_that("a tour is data that R can read", {
  guide <- tour() |>
    scene("Welcome", "What this app does.") |>
    scene("Run", "Runs the model.", at = "go", side = "right") |>
    scene("The result", at = "plot", tab = c(tabs = "Plot"))

  expect_s3_class(guide, "trailer_tour")
  expect_length(guide, 3)
  scenes <- as.data.frame(guide)
  expect_equal(scenes$title, c("Welcome", "Run", "The result"))
  expect_equal(scenes$at, c(NA, "go", "plot"))
  expect_equal(scenes$tab, c(NA, NA, "Plot"))
  expect_equal(scenes$tabs, c(NA, NA, "tabs"))
  expect_equal(scenes$side, c(NA, "right", NA))
  expect_equal(scenes$seconds, reading_time(guide))
  expect_snapshot(guide)
})

test_that("an empty tour prints and has no scenes", {
  expect_length(tour("intro"), 0)
  expect_equal(nrow(as.data.frame(tour())), 0)
  expect_snapshot(tour("intro"))
})

test_that("scenes take longer to read when they say more", {
  guide <- tour() |>
    scene("Hi") |>
    scene("Welcome", paste(rep("word", 40), collapse = " "))
  seconds <- reading_time(guide)
  expect_equal(seconds[[1]], 2)
  expect_gt(seconds[[2]], 12)
  expect_equal(reading_time(guide, min = 0)[[1]], 1.3)
})

test_that("wrong arguments say what is wrong", {
  expect_snapshot(error = TRUE, {
    tour(id = "my tour")
    tour(progress = "yes")
    scene(list(), "Title")
    tour() |> scene(1)
    tour() |> scene("Title", at = c("a", "b"))
    tour() |> scene("Title", side = "middle")
    tour() |> scene("Title", tab = c("Plot", "Table"))
    reading_time(tour(), words_per_minute = 0)
  })
})
