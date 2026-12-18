# a tour is data that R can read

    Code
      guide
    Output
      <tour> tour, 3 scenes
      1. Welcome
      2. Run (at go)
      3. The result (tab tabs/Plot, at plot)

# an empty tour prints and has no scenes

    Code
      tour("intro")
    Output
      <tour> intro, 0 scenes

# wrong arguments say what is wrong

    Code
      tour(id = "my tour")
    Condition
      Error in `tour()`:
      ! `id` must be a valid id, not "my tour".
      i Use letters, digits, "_", "-" and ".", starting with a letter.
    Code
      tour(progress = "yes")
    Condition
      Error in `tour()`:
      ! `progress` must be TRUE or FALSE, not a string.
    Code
      scene(list(), "Title")
    Condition
      Error in `scene()`:
      ! `tour` must be a tour from `tour()`, not an empty list.
    Code
      scene(tour(), 1)
    Condition
      Error in `scene()`:
      ! `title` must be a string, not a number.
    Code
      scene(tour(), "Title", at = c("a", "b"))
    Condition
      Error in `scene()`:
      ! `at` must be a string, not a character vector.
    Code
      scene(tour(), "Title", side = "middle")
    Condition
      Error in `scene()`:
      ! `side` must be one of "top", "right", "bottom", or "left", not "middle".
    Code
      scene(tour(), "Title", tab = c("Plot", "Table"))
    Condition
      Error in `scene()`:
      ! `tab` must be a string, not a character vector.
    Code
      reading_time(tour(), words_per_minute = 0)
    Condition
      Error in `reading_time()`:
      ! `words_per_minute` must be more than 0, not 0.

