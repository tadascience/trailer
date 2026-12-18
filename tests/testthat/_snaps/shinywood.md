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

# play_tour() says what is wrong

    Code
      play_tour(movie, tour())
    Condition
      Error in `play_tour()`:
      ! `tour` has no scenes.
    Code
      play_tour(movie, reactivity, seconds = c(1, 2))
    Condition
      Error in `play_tour()`:
      ! `seconds` must be one number, or 5 (one for each scene).
    Code
      play_tour(movie, reactivity, seconds = -1)
    Condition
      Error in `play_tour()`:
      ! `seconds` must be one number, or 5 (one for each scene).

