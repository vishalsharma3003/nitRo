#' Analyse R code given as text
#'
#' Like [nitro()], but takes the code as a character string. Comments and
#' line breaks are kept exactly as given, so line numbers in the report match
#' the text. The code is never run, so it may refer to objects that do not
#' exist.
#'
#' @param text Character vector of R code. Elements are treated as separate
#'   lines; an element may itself contain line breaks.
#' @inheritParams nitro
#' @return An object of class `"nitro"`, as described in [nitro()], with
#'   `verification`, `benchmark` and `speedup` set to `NULL` and `source`
#'   set to `"text"`.
#' @family analysis functions
#' @export
#' @examples
#' code <- "
#' # count positive values
#' n <- length(which(x > 0))
#' if (class(x) == 'numeric') message('numbers')
#' "
#' res <- nitro_text(code)
#' res
#'
#' # The comment is kept in the optimised code:
#' cat(get_optimised(res), sep = "\n")
nitro_text <- function(text, categories = NULL, severities = NULL) {
  if (!is.character(text)) {
    stop("`text` must be a character vector of R code.", call. = FALSE)
  }
  .check_args(categories, severities, benchmark = FALSE, times = 1L)
  lines <- unlist(strsplit(text, "\r?\n"), use.names = FALSE)
  if (length(text) > 0L && length(lines) == 0L) lines <- ""
  .nitro_static(lines, categories, severities, source = "text", what = "`text`")
}

#' Analyse an R script
#'
#' Like [nitro()], but reads the code from a file. The file is analysed as
#' written, so comments are kept and line numbers match the file. The code is
#' never run and the file is not changed. To save the optimised version, use
#' [write_optimised()].
#'
#' @param path Path to an R script.
#' @inheritParams nitro
#' @return An object of class `"nitro"`, as described in [nitro()], with
#'   `verification`, `benchmark` and `speedup` set to `NULL` and `source`
#'   set to `path`.
#' @family analysis functions
#' @export
#' @examples
#' path <- tempfile(fileext = ".R")
#' writeLines(c(
#'   "# summarise each row",
#'   "row_totals <- apply(m, 1, sum)",
#'   "if (class(df) == \"data.frame\") message(\"ok\")"
#' ), path)
#'
#' res <- nitro_file(path)
#' res
#' unlink(path)
nitro_file <- function(path, categories = NULL, severities = NULL) {
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !file.exists(path) || dir.exists(path)) {
    stop("`path` must be the path of an existing file.", call. = FALSE)
  }
  .check_args(categories, severities, benchmark = FALSE, times = 1L)
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  .nitro_static(lines, categories, severities, source = path, what = "`path`")
}

#' Analyse an existing R function
#'
#' Checks the source code of a function you have already defined. If the
#' function still has its source reference (the default for functions you
#' define in an interactive session or with [source()]), the code is analysed
#' as you wrote it, comments included. Otherwise the deparsed code is used.
#' Line 1 is the line with `function`. The function is never called.
#'
#' The optimised code returned by [get_optimised()] is the full function
#' definition. To use it, assign it to a name, for example
#' `f2 <- eval(parse(text = get_optimised(res)))`.
#'
#' @param fun A function, for example `my_function` (without quotes or
#'   parentheses).
#' @inheritParams nitro
#' @return An object of class `"nitro"`, as described in [nitro()], with
#'   `verification`, `benchmark` and `speedup` set to `NULL` and `source`
#'   set to `"function <name>"`.
#' @family analysis functions
#' @export
#' @examples
#' row_stats <- function(m) {
#'   out <- c()
#'   for (i in 1:nrow(m)) {
#'     out <- c(out, sum(m[i, ]))
#'   }
#'   out
#' }
#' res <- nitro_function(row_stats)
#' res
#'
#' # Turn the optimised code back into a function
#' row_stats2 <- eval(parse(text = get_optimised(res)))
#' m <- matrix(1:6, nrow = 2)
#' identical(row_stats(m), row_stats2(m))
nitro_function <- function(fun, categories = NULL, severities = NULL) {
  name <- paste(deparse(substitute(fun)), collapse = "")
  if (!is.function(fun) || is.primitive(fun)) {
    stop("`fun` must be a function written in R (not a primitive such as sum).",
         call. = FALSE)
  }
  .check_args(categories, severities, benchmark = FALSE, times = 1L)
  src   <- utils::getSrcref(fun)
  lines <- if (is.null(src)) deparse(fun, width.cutoff = 500L) else as.character(src)
  .nitro_static(lines, categories, severities,
                source = paste("function", name), what = "`fun`")
}

.nitro_static <- function(lines, categories, severities, source, what) {
  tryCatch(
    parse(text = lines, keep.source = FALSE),
    error = function(e) {
      msg <- strsplit(conditionMessage(e), "\n", fixed = TRUE)[[1L]][1L]
      stop(what, " is not valid R code (", sub("^<text>:", "line ", msg), ").",
           call. = FALSE)
    }
  )
  .nitro_run(
    lines, categories, severities,
    benchmark = FALSE, times = 1L, envir = globalenv(), source = source
  )
}
