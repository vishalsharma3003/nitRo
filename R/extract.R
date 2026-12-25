#' Extract results from a nitro analysis
#'
#' `get_optimised()` returns the optimised code and `get_findings()` the
#' findings. `as.data.frame()` also returns the findings, so results can be
#' filtered, sorted or saved like any data frame.
#'
#' @param x An object returned by [nitro()], [nitro_text()], [nitro_file()]
#'   or [nitro_function()]; for `as.data.frame()` also [nitro_dir()].
#' @param row.names,optional Ignored; present for compatibility with the
#'   [as.data.frame()] generic.
#' @param ... Ignored.
#' @return `get_optimised()`: the optimised code as a character vector, one
#'   element per line. `get_findings()` and `as.data.frame()`: the data frame
#'   of findings described in [nitro()] (with a leading `file` column for
#'   [nitro_dir()] results).
#' @export
#' @examples
#' res <- nitro(d <- sqrt(v^2), benchmark = FALSE)
#' get_optimised(res)
#' get_findings(res)[, c("rule_id", "severity", "message")]
#'
#' df <- as.data.frame(res)
#' df[df$auto_fix, "rule_id"]
get_optimised <- function(x) {
  .check_nitro(x)
  x$optimised
}

#' @rdname get_optimised
#' @export
get_findings <- function(x) {
  .check_nitro(x)
  x$findings
}

#' @rdname get_optimised
#' @export
as.data.frame.nitro <- function(x, row.names = NULL, optional = FALSE, ...) {
  x$findings
}

#' @rdname get_optimised
#' @export
as.data.frame.nitro_dir <- function(x, row.names = NULL, optional = FALSE, ...) {
  x$findings
}

#' Save the optimised code to a file
#'
#' Writes the optimised code from a nitro analysis to a file. Nothing is
#' written unless you call this function; nitRo never changes your files on
#' its own.
#'
#' @param x An object returned by [nitro()], [nitro_text()], [nitro_file()]
#'   or [nitro_function()].
#' @param path File to write to.
#' @param overwrite Logical. If `FALSE` (the default), stop with an error
#'   when `path` already exists. Set to `TRUE` to replace the file, for
#'   example to write the optimised version over the script you analysed.
#' @return `path`, invisibly.
#' @export
#' @examples
#' script <- tempfile(fileext = ".R")
#' writeLines(c("# column means", "avg <- apply(m, 2, mean)"), script)
#'
#' res <- nitro_file(script)
#' out <- tempfile(fileext = ".R")
#' write_optimised(res, out)
#' readLines(out)
#'
#' unlink(c(script, out))
write_optimised <- function(x, path, overwrite = FALSE) {
  .check_nitro(x)
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
    stop("`path` must be a single file path.", call. = FALSE)
  }
  if (!is.logical(overwrite) || length(overwrite) != 1L || is.na(overwrite)) {
    stop("`overwrite` must be TRUE or FALSE.", call. = FALSE)
  }
  if (file.exists(path) && !overwrite) {
    stop("`path` already exists. Use `overwrite = TRUE` to replace it.",
         call. = FALSE)
  }
  writeLines(x$optimised, path, useBytes = TRUE)
  invisible(path)
}
