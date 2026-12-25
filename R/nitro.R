#' Find and fix slow or unsafe patterns in R code
#'
#' `nitro()` takes R code the same way [microbenchmark::microbenchmark()]
#' does: write the code directly as the first argument, wrapped in `{ }` if
#' it spans several lines. The code is checked against every rule (see
#' [list_rules()]) without being run. Rules that have an automatic fix are
#' applied to produce an optimised version. If at least one fix was applied
#' and `benchmark = TRUE`, both versions are then run to confirm they give
#' identical results and to time them.
#'
#' @section How the code is read:
#' The expression is captured with [substitute()] and turned back into text
#' with [deparse()]. Comments are therefore dropped and the code is
#' re-formatted in R's standard layout. Line numbers in the report refer to
#' this re-formatted code, which is stored in the `original` element of the
#' result. To keep comments and your own line numbers, use [nitro_text()],
#' [nitro_file()] or [nitro_function()].
#'
#' @section What is run, and where:
#' Finding patterns and rewriting code never runs it. When `benchmark = TRUE`
#' and at least one fix was applied, the original and optimised code are each
#' run once to verify the result, then `times` more times each to benchmark
#' them. Every run happens in a new environment whose parent is `envir`, so
#' the code can read your variables but does not change them. Other side
#' effects (writing files, printing, network access) happen on every run, so
#' use `benchmark = FALSE` for such code. The random seed is reset to the same
#' value before each verification run, and your own `.Random.seed` is
#' restored afterwards.
#'
#' The two versions count as equivalent when the value of the last expression
#' and every variable the code creates are [identical()]. If the optimised
#' code fails or gives a different result, it is not benchmarked and the
#' report says so.
#'
#' @param code R code to analyse. Write it unquoted, as in a script; use
#'   `{ }` for several lines.
#' @param categories Character vector of rule categories to check, or `NULL`
#'   (the default) for all. Any of `"base_safety"`, `"allocation"`,
#'   `"loop_replacement"`, `"dplyr"`, `"data_table"`, `"file_io"`,
#'   `"strings"`, `"math"` and `"parallel"`.
#' @param severities Character vector of severity levels to check, or `NULL`
#'   (the default) for all. Any of `"error_prone"`, `"warning"`,
#'   `"suggestion"` and `"style"`.
#' @param benchmark Logical. If `TRUE` (the default) and a fix was applied,
#'   run both versions to verify and time them. Use `FALSE` when the code
#'   cannot or should not be run, for example because it refers to objects
#'   that do not exist.
#' @param times Number of timed runs of each version. Passed to
#'   [microbenchmark::microbenchmark()].
#' @param envir Environment the code is run in when `benchmark = TRUE`.
#'   Defaults to the environment `nitro()` is called from.
#'
#' @return An object of class `"nitro"`: a list with elements
#' \describe{
#'   \item{original}{Character vector: the code that was analysed.}
#'   \item{optimised}{Character vector: the code after automatic fixes.
#'     The same as `original` if no fix applied.}
#'   \item{findings}{Data frame with one row per rule that matched and
#'     columns `rule_id`, `category`, `severity`, `auto_fix`, `line`,
#'     `message`, `detail` and `reference`.}
#'   \item{changes}{Data frame with one row per line changed by a fix and
#'     columns `line`, `rule_id`, `before` and `after`.}
#'   \item{verification}{`NULL` if the code was not run, otherwise a list
#'     with `status` (`"identical"`, `"different"`, `"original_error"` or
#'     `"optimised_error"`) and `message`.}
#'   \item{benchmark}{`NULL`, or the `microbenchmark` object.}
#'   \item{speedup}{`NULL`, or a list with `median_original_ns`,
#'     `median_optimised_ns` and `speedup`, the ratio of the two medians.}
#'   \item{source}{Where the code came from: `"expression"`, `"text"`, a
#'     file path, or `"function <name>"`.}
#' }
#' Printing the object shows a report; see [print.nitro()].
#'
#' @family analysis functions
#' @seealso [get_optimised()], [get_findings()] and [write_optimised()] to
#'   use the result; [explain_rule()] for details of a finding.
#' @export
#'
#' @examples
#' # 1. Analysis only: the code refers to objects that do not exist,
#' #    so it is not run.
#' nitro({
#'   total <- 0
#'   for (i in 1:length(values)) {
#'     total <- total + values[i]
#'   }
#' }, benchmark = FALSE)
#'
#' # 2. Analysis, automatic fixes, verification and benchmark.
#' m <- matrix(runif(1e4), nrow = 100)
#' res <- nitro({
#'   row_totals <- apply(m, 1, sum)
#'   col_means  <- apply(m, 2, mean)
#' }, times = 10)
#' res
#' get_optimised(res)
#'
#' # 3. Only check for patterns that can cause wrong results.
#' nitro(if (x == NA) x <- 0, severities = "error_prone", benchmark = FALSE)
nitro <- function(code,
                  categories = NULL,
                  severities = NULL,
                  benchmark  = TRUE,
                  times      = 100L,
                  envir      = parent.frame()) {
  .check_args(categories, severities, benchmark, times)
  if (!is.environment(envir)) {
    stop("`envir` must be an environment.", call. = FALSE)
  }
  lines <- .capture_code(substitute(code))
  .nitro_run(
    lines, categories, severities,
    benchmark = benchmark, times = as.integer(times), envir = envir,
    source = "expression"
  )
}

.nitro_run <- function(lines, categories, severities, benchmark, times,
                       envir, source) {
  findings  <- .analyse(lines, categories, severities)
  rewritten <- .rewrite(lines, findings)
  changed   <- !identical(lines, rewritten$code)

  verification <- NULL
  bench        <- NULL
  speedup      <- NULL

  if (benchmark && changed) {
    original  <- .parse_lines(lines)
    optimised <- .parse_lines(rewritten$code)
    if (is.null(optimised)) {
      verification <- list(
        status  = "optimised_error",
        message = "The optimised code could not be parsed."
      )
    } else {
      verification <- .verify(original, optimised, envir)
      if (identical(verification$status, "identical")) {
        bench   <- .benchmark(original, optimised, envir, times)
        speedup <- .speedup(bench)
      }
    }
  }

  structure(
    list(
      original     = lines,
      optimised    = rewritten$code,
      findings     = findings,
      changes      = rewritten$changes,
      verification = verification,
      benchmark    = bench,
      speedup      = speedup,
      source       = source
    ),
    class = "nitro"
  )
}

.parse_lines <- function(lines) {
  tryCatch(
    as.list(parse(text = lines, keep.source = FALSE)),
    error = function(e) NULL
  )
}
