# play_tour() adds the steps of a tour to a movie

    Code
      movie
    Output
      <movie> tour.mp4, 1920 x 1080, 20 images per second
       1. run_js("trailer.start(\"tour\", { strict: true })")
       2. expect_js("trailer.showing(\"tour\", 1)")
       3. pause(2.8)
       4. click(".driver-popover-next-btn")
       5. expect_js("trailer.showing(\"tour\", 2)")
       6. pause(3.1)
       7. click(".driver-popover-next-btn")
       8. expect_js("trailer.showing(\"tour\", 3)")
       9. pause(2)
      10. click(".driver-popover-next-btn")
      11. expect_js("trailer.showing(\"tour\", 4)")
      12. pause(2)
      13. click(".driver-popover-next-btn")
      14. expect_js("trailer.showing(\"tour\", 5)")
      15. pause(3.7)
      16. click(".driver-popover-next-btn")
      17. expect_js("!trailer.state(\"tour\").active")

# tour_movie() and play_tour() say what is wrong

    Code
      tour_movie(movie, tour())
    Condition
      Error in `tour_movie()`:
      ! `tour` has no scenes.
    Code
      tour_movie(list(), reactivity)
    Condition
      Error in `tour_movie()`:
      ! `movie` must be a movie from `shinywood::movie()`, not an empty list.
    Code
      play_tour(movie)
    Condition
      Error in `play_tour()`:
      ! This movie has no tour.
      i Give it one with `tour_movie(guide)` first.
    Code
      play_tour(tour_movie(movie, reactivity), seconds = c(1, 2))
    Condition
      Error in `play_tour()`:
      ! `seconds` must be one number, or 5 (one for each scene).
    Code
      play_tour(tour_movie(movie, reactivity), seconds = -1)
    Condition
      Error in `play_tour()`:
      ! `seconds` must be one number, or 5 (one for each scene).

# play_scene() and end_tour() play a tour scene by scene

    Code
      movie
    Output
      <movie> tour.mp4, 1920 x 1080, 20 images per second
       1. run_js("trailer.start(\"tour\", { strict: true })")
       2. expect_js("trailer.showing(\"tour\", 1)")
       3. pause(2.8)
       4. expect_js("trailer.showing(\"tour\", 1)")
       5. click(".driver-popover-next-btn")
       6. expect_js("trailer.showing(\"tour\", 2)")
       7. pause(1)
       8. click("dataset")
       9. expect_js("trailer.showing(\"tour\", 2)")
      10. run_js("document.querySelector('.driver-popover-next-btn').click()")
      11. expect_js("trailer.showing(\"tour\", 3)")
      12. pause(2)
      13. expect_js("trailer.showing(\"tour\", 3)")
      14. click(".driver-popover-next-btn")
      15. expect_js("!trailer.state(\"tour\").active")

# play_scene() says what is wrong

    Code
      play_scene(toured, "Nothing")
    Condition
      Error in `play_scene()`:
      ! `scene` must be the title of a scene, and no scene is "Nothing".
    Code
      play_scene(twice, "Same")
    Condition
      Error in `play_scene()`:
      ! Scenes 1 and 2 have the title "Same".
      i Use the number of the scene.
    Code
      play_scene(toured, 4)
    Condition
      Error in `play_scene()`:
      ! `scene` must be the number of a scene, from 1 to 3, or its title.
    Code
      play_scene(toured, 1.5)
    Condition
      Error in `play_scene()`:
      ! `scene` must be the number of a scene, from 1 to 3, or its title.
    Code
      play_scene(toured, 2, start = TRUE)
    Condition
      Error in `play_scene()`:
      ! A tour starts with its first scene, not scene 2.
      i Use `start = FALSE` when the tour already shows.
    Code
      play_scene(toured, 2, seconds = -1)
    Condition
      Error in `play_scene()`:
      ! `seconds` must be 0 or more, not -1.
    Code
      play_scene(movie, 1)
    Condition
      Error in `play_scene()`:
      ! This movie has no tour.
      i Give it one with `tour_movie(guide)` first.
    Code
      end_tour(movie)
    Condition
      Error in `end_tour()`:
      ! This movie has no tour.
      i Give it one with `tour_movie(guide)` first.

