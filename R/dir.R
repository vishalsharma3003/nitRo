#' Analyse every R script in a folder or package
#'
#' Runs [nitro_file()] on each R script in `path` and combines the results.
#' Use it to review a whole project or package at once. No code is run and
#' no file is changed.
#'
#' Files that are not valid R code are skipped and listed in the `errors`
#' element of the result rather than stopping the whole analysis.
#'
#' @param path Folder to search. Defaults to the working directory.
#' @param recursive Logical. If `TRUE` (the default), also search sub-folders.
#' @param pattern Regular expression for the file names to include. The
#'   default matches files ending in `.R` or `.r`.
#' @inheritParams nitro
#' @return An object of class `"nitro_dir"`: a list with elements
#' \describe{
#'   \item{path}{The folder that was searched.}
#'   \item{results}{Named list of `"nitro"` objects, one per file that could
#'     be analysed, named by the file path relative to `path`.}
#'   \item{findings}{Data frame of all findings with a leading `file` column,
#'     otherwise the same columns as in [nitro()].}
#'   \item{errors}{Data frame with columns `file` and `message` for files
#'     that could not be parsed.}
#' }
#' Printing the object shows a summary per file and the most frequent rules.
#' `as.data.frame()` returns the `findings` data frame.
#' @family analysis functions
#' @export
#' @examples
#' project <- file.path(tempdir(), "nitro-example")
#' dir.create(file.path(project, "R"), recursive = TRUE)
#' writeLines("totals <- apply(m, 1, sum)", file.path(project, "R", "a.R"))
#' writeLines(c("for (i in 1:length(x)) {", "  out <- c(out, x[i])", "}"),
#'            file.path(project, "R", "b.R"))
#'
#' res <- nitro_dir(project)
#' res
#' head(as.data.frame(res)[, c("file", "rule_id", "line")])
#'
#' unlink(project, recursive = TRUE)
nitro_dir <- function(path = ".", recursive = TRUE, pattern = "\\.[Rr]$",
                      categories = NULL, severities = NULL) {
  if (!is.character(path) || length(path) != 1L || is.na(path) || !dir.exists(path)) {
    stop("`path` must be the path of an existing folder.", call. = FALSE)
  }
  .check_args(categories, severities, benchmark = FALSE, times = 1L)

  files <- sort(list.files(path, pattern = pattern, recursive = recursive,
                           full.names = FALSE, all.files = FALSE))
  files <- files[!dir.exists(file.path(path, files))]
  if (length(files) == 0L) {
    stop("No files matching `pattern` were found in `path`.", call. = FALSE)
  }

  results <- list()
  errors  <- data.frame(file = character(0), message = character(0),
                        stringsAsFactors = FALSE)
  for (f in files) {
    res <- tryCatch(
      nitro_file(file.path(path, f), categories = categories, severities = severities),
      error = function(e) e
    )
    if (inherits(res, "error")) {
      msg <- sub("^`path` is ", "", conditionMessage(res))
      errors[nrow(errors) + 1L, ] <- list(f, msg)
    } else {
      res$source <- f
      results[[f]] <- res
    }
  }

  pieces <- lapply(names(results), function(f) {
    fi <- results[[f]]$findings
    if (nrow(fi) == 0L) return(NULL)
    cbind(file = f, fi, stringsAsFactors = FALSE)
  })
  pieces <- Filter(Negate(is.null), pieces)
  findings <- if (length(pieces) == 0L) {
    cbind(file = character(0), .empty_findings(), stringsAsFactors = FALSE)
  } else {
    do.call(rbind, pieces)
  }
  rownames(findings) <- NULL

  structure(
    list(path = path, results = results, findings = findings, errors = errors),
    class = "nitro_dir"
  )
}

#' Print a summary of a folder analysis
#'
#' @param x An object returned by [nitro_dir()].
#' @param n Maximum number of rules to list under "Most frequent rules".
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
#' @examples
#' project <- file.path(tempdir(), "nitro-print-example")
#' dir.create(project)
#' writeLines("n <- length(which(x > 0))", file.path(project, "count.R"))
#' print(nitro_dir(project), n = 3)
#' unlink(project, recursive = TRUE)
print.nitro_dir <- function(x, n = 10L, ...) {
  f <- x$findings
  cli::cat_rule(left = paste("nitRo report for", x$path))
  cli::cat_line(
    length(x$results), " file", if (length(x$results) == 1L) "" else "s",
    " analysed, ", nrow(f), " finding", if (nrow(f) == 1L) "" else "s",
    " (", sum(f$auto_fix), " with an automatic fix)"
  )

  if (length(x$results) > 0L) {
    per_file <- do.call(rbind, lapply(names(x$results), function(name) {
      sev <- table(factor(x$results[[name]]$findings$severity,
                          levels = .nitro_severities))
      data.frame(file = name, t(as.vector(sev)),
                 fixable = sum(x$results[[name]]$findings$auto_fix),
                 check.names = FALSE, stringsAsFactors = FALSE)
    }))
    names(per_file)[2:5] <- .nitro_severities
    cli::cat_line()
    print(per_file, row.names = FALSE)
  }

  if (nrow(f) > 0L) {
    counts <- sort(table(f$rule_id), decreasing = TRUE)
    counts <- utils::head(counts, n)
    msgs   <- f$message[match(names(counts), f$rule_id)]
    cli::cat_line()
    cli::cat_rule(left = "Most frequent rules")
    cli::cat_line(sprintf("%-9s %3d file%s  %s", names(counts), as.integer(counts),
                          ifelse(counts == 1L, " ", "s"), msgs))
    cli::cat_line()
    cli::cat_line("Use explain_rule(\"<id>\") for details, or print(x$results[[\"<file>\"]])",
                  " for one file.")
  }

  if (nrow(x$errors) > 0L) {
    cli::cat_line()
    cli::cat_rule(left = "Files that could not be parsed")
    cli::cat_line(paste0(x$errors$file, ": ", x$errors$message))
  }
  invisible(x)
}
