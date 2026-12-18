check_tour <- function(tour, call = rlang::caller_env()) {
  if (!inherits(tour, "trailer_tour")) {
    cli::cli_abort(
      "{.arg tour} must be a tour from {.fn tour}, not {.obj_type_friendly {tour}}.",
      call = call
    )
  }
}

check_string <- function(
  x,
  null = FALSE,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (null && is.null(x)) {
    return(invisible())
  }
  if (!rlang::is_string(x) || is.na(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a string, not {.obj_type_friendly {x}}.",
      arg = arg,
      call = call
    )
  }
}

check_flag <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be {.val {TRUE}} or {.val {FALSE}}, not {.obj_type_friendly {x}}.",
      arg = arg,
      call = call
    )
  }
}

check_number <- function(
  x,
  above = NULL,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!is.numeric(x) || length(x) != 1 || !is.finite(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a number, not {.obj_type_friendly {x}}.",
      arg = arg,
      call = call
    )
  }
  if (!is.null(above) && x <= above) {
    cli::cli_abort(
      "{.arg {arg}} must be more than {above}, not {x}.",
      arg = arg,
      call = call
    )
  }
}

# Ids end up in the names of inputs, and in JavaScript.
check_id <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  check_string(x, arg = arg, call = call)
  if (!grepl("^[A-Za-z][A-Za-z0-9_.-]*$", x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a valid id, not {.val {x}}.",
        i = "Use letters, digits, {.val _}, {.val -} and {.val .}, starting with a letter."
      ),
      arg = arg,
      call = call
    )
  }
}

check_tab <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (is.null(x)) {
    return(invisible())
  }
  check_string(x, arg = arg, call = call)
  if (!is.null(names(x)) && !nzchar(names(x))) {
    cli::cli_abort(
      "The name of {.arg {arg}} must be the id of a set of tabs.",
      arg = arg,
      call = call
    )
  }
}
