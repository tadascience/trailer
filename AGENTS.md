# trailer

R package of guided tours for Shiny apps. A tour is written with `tour()` and scenes
added with a pipe, shown in the app with driver.js, and filmed with shinywood's
`play_tour()`.

## Build and test

Run R with English messages:

```sh
LANGUAGE=en Rscript -e 'devtools::document()'
LANGUAGE=en Rscript -e 'devtools::test()'
LANGUAGE=en Rscript -e 'devtools::check()'
air format .
```

The tests that film need shinywood, Chrome, and av or `ffmpeg`, and are skipped
without them. They take about 40 seconds: run one file with
`devtools::test(filter = "shinywood")`. They film example apps of shiny itself
(`03_reactivity`, `06_tabsets`), with a tour added to their UI by
`example_app()` in `tests/testthat/helper.R`. After changing what is drawn, look at a
video: tests do not see it.

## Where things are

| Path | Content |
| --- | --- |
| `R/tour.R` | `tour()`, `scene()`: tours as data |
| `R/shiny.R` | `use_tour()`, `start_tour()`, `tour_button()`: tours in an app |
| `R/shinywood.R` | `tour_movie()`, `play_tour()`, `play_scene()`, `end_tour()`: steps of shinywood that film a tour |
| `inst/www/trailer.js` | In the page: tabs, waiting for elements, inputs, `window.trailer` |
| `inst/www/driver.*` | driver.js, as released on npm. Do not edit |

## Design

- **A tour is data.** Scenes are a plain list that R can print, count and check, and
  that goes to the page as JSON. No JavaScript in strings.
- **driver.js 1.x**, MIT. Bundled as its IIFE build. To update it, copy `dist/driver.js.iife.js`
  and `dist/driver.css` from the npm package, and run the filmed tests.
- **trailer.js owns the order of scenes,** not driver.js: before a scene, it opens its
  tab and waits for its element, then asks driver.js to show it.
- **Targets as in shinywood:** an id, preferring a bound input, then a CSS selector. An
  input is shown with its label (`.shiny-input-container`). Elements with
  `display: contents`, such as table and UI outputs, are shown by what they contain:
  their one element, or `#trailer-area`, an element over all of them.
- **Filming fails when a scene does not show.** `trailer.showing(id, n)` is `true`, or
  says why not, and shinywood's `expect_js()` quotes it.
- **Scenes can be played one by one,** with steps of shinywood in between that act in
  the app. Each `play_scene()` checks that the scene before still shows. Popups that
  inputs open (selectize, menus, date pickers) are `allowedElements` of driver.js,
  raised above its overlay and above the text of the scene, as a menu would be.
- **A movie carries its tour,** as an attribute set by `tour_movie()`, so that the steps
  that play it need only the movie. shinywood keeps attributes as it adds steps.
- **The server knows,** from `<id>_active`, `<id>_scene` and `<id>_ended` (an event).

## Conventions

- Roxygen with markdown, testthat 3e, native pipe, formatted with Air.
- Names do not mask functions of base R and its default packages: scenes are added with
  `scene()`, not `step()` (stats).
- No macOS jobs in pull requests.
- Videos are never committed.
