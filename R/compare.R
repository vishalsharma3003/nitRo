#' Compare several ways of writing the same code
#'
#' Benchmarks two or more alternative versions of some code, after checking
#' that they all give the same result as the first one. Pass the versions the
#' same way as to [microbenchmark::microbenchmark()]: unquoted, optionally
#' named, wrapped in `{ }` when they span several lines. Use it to test your
#' own rewrites, including ones nitRo suggests but cannot make
#' automatically.
#'
#' Each version is first run once in a new environment whose parent is
#' `envir`, with the random seed set to the same value. A version matches the
#' first one when every variable that both versions create is [identical()]
#' in the two. Variables that only one version creates, such as a loop
#' counter, are ignored. If the two versions create no variable in common,
#' the values of their last expressions are compared instead. Versions that
#' fail or do not match are reported and left out of the timings. The remaining versions
#' are then timed with [microbenchmark::microbenchmark()], again each in its
#' own environment, so your variables are not changed. Your own
#' `.Random.seed` is restored afterwards.
#'
#' @param ... Two or more versions of the code. Names are used as labels;
#'   unnamed versions are labelled with their code.
#' @param times Number of timed runs of each version.
#' @param check Logical. If `TRUE` (the default), check that every version
#'   gives the same result as the first before timing. If `FALSE`, time all
#'   versions without checking.
#' @param envir Environment the code is run in. Defaults to the environment
#'   `compare_code()` is called from.
#' @return An object of class `"nitro_comparison"`: a list with elements
#' \describe{
#'   \item{results}{Data frame with one row per version and columns `expr`
#'     (label), `matches_first` (`TRUE`, `FALSE` or `NA` when not checked),
#'     `status` (`"baseline"`, `"identical"`, `"different"`, `"error"` or
#'     `"not checked"`), `median_ns`, `relative` (median time divided by the
#'     fastest median; 1 is fastest) and `message`.}
#'   \item{benchmark}{The `microbenchmark` object, or `NULL` if fewer than
#'     two versions could be timed.}
#' }
#' @seealso [nitro()], which makes and benchmarks the automatic rewrites for
#'   you.
#' @export
#' @examples
#' x <- runif(1e4)
#' compare_code(
#'   loop = {
#'     out <- numeric(length(x))
#'     for (i in seq_along(x)) out[i] <- x[i] * 2
#'   },
#'   vectorised = {
#'     out <- x * 2
#'   },
#'   times = 20
#' )
#'
#' # A version that gives a different result is reported, not timed
#' compare_code(
#'   any(x > 0.99),
#'   sum(x > 0.99),
#'   times = 10
#' )
compare_code <- function(..., times = 100L, check = TRUE, envir = parent.frame()) {
  exprs <- as.list(substitute(list(...)))[-1L]
  if (length(exprs) < 2L) {
    stop("Supply at least two versions of the code to compare.", call. = FALSE)
  }
  .check_args(NULL, NULL, benchmark = TRUE, times = times)
  if (!is.logical(check) || length(check) != 1L || is.na(check)) {
    stop("`check` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!is.environment(envir)) {
    stop("`envir` must be an environment.", call. = FALSE)
  }
  labels <- names(exprs)
  if (is.null(labels)) labels <- rep("", length(exprs))
  unnamed <- !nzchar(labels)
  labels[unnamed] <- vapply(exprs[unnamed], function(e) {
    txt <- paste(trimws(deparse(e, width.cutoff = 500L)), collapse = " ")
    if (nchar(txt) > 40L) paste0(substr(txt, 1L, 37L), "...") else txt
  }, character(1))
  labels <- make.unique(labels, sep = "_")

  n       <- length(exprs)
  status  <- rep("not checked", n)
  message <- rep("", n)
  if (isTRUE(check)) {
    .with_preserved_seed({
      runs <- lapply(exprs, function(e) .run_once(list(e), envir))
    })
    base <- runs[[1L]]
    if (base$error) {
      stop("The first version failed, so there is nothing to compare against: ",
           conditionMessage(base$value), call. = FALSE)
    }
    status[1L] <- "baseline"
    for (i in seq_len(n)[-1L]) {
      r <- runs[[i]]
      if (r$error) {
        status[i]  <- "error"
        message[i] <- conditionMessage(r$value)
      } else if (.same_result(base, r)) {
        status[i] <- "identical"
      } else {
        status[i]  <- "different"
        message[i] <- "Result differs from the first version."
      }
    }
  }

  timed <- status %in% c("baseline", "identical", "not checked")
  bench <- NULL
  med   <- rep(NA_real_, n)
  if (sum(timed) >= 2L) {
    calls <- lapply(which(timed), function(i) {
      bquote(eval(quote(.(exprs[[i]])), new.env(parent = .(envir))))
    })
    names(calls) <- labels[timed]
    bench <- .with_preserved_seed(
      microbenchmark::microbenchmark(list = calls, times = as.integer(times))
    )
    m <- tapply(bench$time, bench$expr, stats::median)
    med[timed] <- unname(m[labels[timed]])
  }

  results <- data.frame(
    expr          = labels,
    matches_first = ifelse(status == "not checked", NA,
                           status %in% c("baseline", "identical")),
    status        = status,
    median_ns     = med,
    relative      = med / min(med, na.rm = !all(is.na(med))),
    message       = message,
    stringsAsFactors = FALSE
  )
  structure(list(results = results, benchmark = bench), class = "nitro_comparison")
}

#' Print a code comparison
#'
#' @param x An object returned by [compare_code()].
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
#' @examples
#' v <- runif(1000)
#' print(compare_code(sqrt(v^2), abs(v), times = 10))
print.nitro_comparison <- function(x, ...) {
  r <- x$results
  cli::cat_rule(left = "nitRo comparison")
  width <- max(nchar(r$expr), 7L)
  cli::cat_line(sprintf("%-*s  %-11s  %10s  %8s", width, "version", "result",
                        "median", "relative"))
  for (i in seq_len(nrow(r))) {
    timing <- if (is.na(r$median_ns[i])) "-" else .format_ns(r$median_ns[i])
    rel    <- if (is.na(r$relative[i])) "-" else sprintf("%.2f", r$relative[i])
    cli::cat_line(sprintf("%-*s  %-11s  %10s  %8s", width, r$expr[i], r$status[i],
                          timing, rel))
  }
  problems <- r[nzchar(r$message), , drop = FALSE]
  if (nrow(problems) > 0L) {
    cli::cat_line()
    cli::cat_line(paste0(problems$expr, ": ", problems$message))
  }
  if (!is.null(x$benchmark)) {
    cli::cat_line()
    cli::cat_line("relative = median time / fastest median (1.00 is fastest); ",
                  nrow(x$benchmark) / sum(!is.na(r$median_ns)), " runs each.")
  }
  invisible(x)
}

.same_result <- function(a, b) {
  va <- as.list(a$env, all.names = TRUE, sorted = TRUE)
  vb <- as.list(b$env, all.names = TRUE, sorted = TRUE)
  common <- intersect(names(va), names(vb))
  if (length(common) == 0L) {
    return(identical(a$value, b$value))
  }
  identical(va[common], vb[common])
}
