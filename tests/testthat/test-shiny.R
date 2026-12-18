test_that("use_tour() puts the tour in the page, with what shows it", {
  guide <- tour("intro") |>
    scene("Welcome", "</script> is safe.") |>
    scene("Run", at = "go", tab = c(tabs = "Plot"))
  html <- use_tour(guide, start = TRUE)

  deps <- htmltools::findDependencies(html)
  expect_equal(deps[[1]]$name, "trailer")
  expect_setequal(
    deps[[1]]$script,
    c("driver.js.iife.js", "trailer.js")
  )
  files <- file.path(system.file("www", package = "trailer"), deps[[1]]$script)
  expect_true(all(file.exists(files)))

  text <- as.character(html)
  expect_match(text, 'data-trailer-tour="intro"', fixed = TRUE)
  expect_match(text, 'data-trailer-start="true"', fixed = TRUE)
  expect_no_match(text, "</script> is", fixed = TRUE)

  json <- sub("^.*?>(.*)</script>$", "\\1", text)
  data <- jsonlite::fromJSON(json, simplifyVector = FALSE)
  expect_equal(data$id, "intro")
  expect_equal(data$nextBtnText, "Next")
  expect_equal(data$scenes[[1]]$text, "</script> is safe.")
  expect_equal(
    data$scenes[[2]],
    list(title = "Run", at = "go", tab = "Plot", tabs = "tabs")
  )
})

test_that("a tour can start without use_tour()", {
  expect_no_match(as.character(use_tour(tour())), "data-trailer-start")
})

test_that("the server starts and stops tours", {
  sent <- list()
  session <- list(
    sendCustomMessage = \(type, message) {
      sent[[length(sent) + 1]] <<- list(type = type, message = message)
    }
  )
  guide <- tour("intro") |> scene("Welcome")

  start_tour(guide, session = session)
  start_tour("intro", session = session)
  stop_tour(guide, session = session)

  expect_equal(
    vapply(sent, \(x) x$type, ""),
    c("trailer-start", "trailer-start", "trailer-stop")
  )
  expect_equal(sent[[1]]$message$tour$scenes[[1]]$title, "Welcome")
  expect_equal(sent[[2]]$message, list(id = "intro"))
  expect_equal(sent[[3]]$message, list(id = "intro"))
  expect_snapshot(start_tour(guide, session = NULL), error = TRUE)
})

test_that("tour_button() starts the tour", {
  button <- tour_button(tour("intro"), "Show me", class = "btn-primary")
  expect_equal(button$attribs$id, "intro_button")
  expect_equal(button$attribs$`data-trailer-start`, "intro")
  expect_match(as.character(button), "Show me")
  expect_match(as.character(button), "btn-primary")
})
