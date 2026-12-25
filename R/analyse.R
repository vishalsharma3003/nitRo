#' Capture an unevaluated expression as lines of code
#'
#' A `{` block is split into its top-level statements; anything else is
#' deparsed as a single statement. Comments are not kept, because R drops
#' them when it parses the expression.
#'
#' @param expr An unevaluated expression, as returned by `substitute()`.
#' @return A character vector with one element per line.
#' @noRd
.capture_code <- function(expr) {
  statements <- if (is.call(expr) && identical(expr[[1L]], as.name("{"))) {
    as.list(expr)[-1L]
  } else {
    list(expr)
  }
  if (length(statements) == 0L) {
    return(character(0))
  }
  lines <- lapply(statements, deparse, width.cutoff = 500L)
  unlist(lines, use.names = FALSE)
}

#' Line numbers that lie inside the body of a loop
#'
#' Uses R's parser, so it is exact: a line counts as "in a loop" when it is
#' part of a `for`, `while` or `repeat` expression.
#'
#' @param lines Character vector of code.
#' @return Integer vector of line numbers.
#' @noRd
.loop_lines <- function(lines) {
  exprs <- tryCatch(parse(text = lines, keep.source = TRUE), error = function(e) NULL)
  if (is.null(exprs)) {
    return(integer(0))
  }
  pd <- utils::getParseData(exprs)
  if (is.null(pd) || nrow(pd) == 0L) {
    return(integer(0))
  }
  loops <- pd[pd$token %in% c("FOR", "WHILE", "REPEAT"), , drop = FALSE]
  if (nrow(loops) == 0L) {
    return(integer(0))
  }
  parents <- pd[match(loops$parent, pd$id), , drop = FALSE]
  sort(unique(unlist(Map(seq, parents$line1, parents$line2))))
}

#' Lines on which a rule fires, or NULL if it does not fire
#'
#' Only matches that start in code count; matches that start inside a
#' comment or a string literal are ignored. The same applies to the rule's
#' `context` and `exclude` patterns.
#'
#' @return `NULL` if the rule does not fire, otherwise an integer vector of
#'   the line numbers on which a match starts.
#' @noRd
.rule_hits <- function(rule, code, ranges, loop_lines) {
  hits <- .code_matches(code, rule$pattern, ranges)
  if (nrow(hits) == 0L) return(NULL)
  if (!is.na(rule$context) && nrow(.code_matches(code, rule$context, ranges)) == 0L) {
    return(NULL)
  }
  if (!is.na(rule$exclude) && nrow(.code_matches(code, rule$exclude, ranges)) > 0L) {
    return(NULL)
  }
  lines <- sort(unique(.line_of(code, hits[, 1L])))
  if (isTRUE(rule$in_loop)) {
    lines <- intersect(lines, loop_lines)
    if (length(lines) == 0L) return(NULL)
  }
  lines
}

#' Match code against the rule registry
#'
#' @param lines Character vector of code, one element per line.
#' @param categories,severities Optional filters, see [nitro()].
#' @return A data frame of findings, one row per rule that fired, ordered by
#'   severity and then by rule id.
#' @noRd
.analyse <- function(lines, categories = NULL, severities = NULL) {
  code       <- .join_lines(lines)
  ranges     <- .masked_ranges(code)
  loop_lines <- .loop_lines(lines)
  rules      <- .get_rules(category = categories, severity = severities)
  hits       <- lapply(rules, .rule_hits, code = code, ranges = ranges,
                       loop_lines = loop_lines)
  fired      <- !vapply(hits, is.null, logical(1))
  rules      <- rules[fired]
  hits       <- hits[fired]

  if (length(rules) == 0L) {
    return(.empty_findings())
  }

  out <- data.frame(
    rule_id   = vapply(rules, `[[`, character(1), "id"),
    category  = vapply(rules, `[[`, character(1), "category"),
    severity  = vapply(rules, `[[`, character(1), "severity"),
    auto_fix  = vapply(rules, `[[`, logical(1), "auto_fix"),
    line      = vapply(hits, function(h) {
      if (length(h) == 0L) NA_character_ else paste(h, collapse = ", ")
    }, character(1)),
    message   = vapply(rules, `[[`, character(1), "message"),
    detail    = vapply(rules, `[[`, character(1), "detail"),
    reference = vapply(rules, `[[`, character(1), "reference"),
    stringsAsFactors = FALSE
  )

  rank <- match(out$severity, .nitro_severities)
  out  <- out[order(rank, out$rule_id), , drop = FALSE]
  rownames(out) <- NULL
  out
}

.empty_findings <- function() {
  data.frame(
    rule_id   = character(0),
    category  = character(0),
    severity  = character(0),
    auto_fix  = logical(0),
    line      = character(0),
    message   = character(0),
    detail    = character(0),
    reference = character(0),
    stringsAsFactors = FALSE
  )
}
