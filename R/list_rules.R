#' List the rules nitRo checks
#'
#' @param category Optional character vector of categories to keep. See
#'   [nitro()] for the possible values.
#' @param severity Optional character vector of severity levels to keep.
#' @param details Logical. If `TRUE`, add the columns `in_loop`, `detail`,
#'   `example_bad` and `example_good`. Default `FALSE`.
#' @return A data frame with one row per rule and columns `id`, `category`,
#'   `severity`, `auto_fix` (whether nitRo rewrites matches automatically),
#'   `message` and `reference`. With `details = TRUE` it also has
#'   `in_loop` (whether the rule only fires inside a loop), `detail` (the
#'   full explanation), `example_bad` (code that triggers the rule) and
#'   `example_good` (a better way to write it).
#' @seealso [explain_rule()] to print one rule in full.
#' @export
#' @examples
#' rules <- list_rules()
#' nrow(rules)
#' table(rules$category, rules$severity)
#'
#' # Rules that rewrite code automatically
#' rules[rules$auto_fix, c("id", "message")]
#'
#' # Examples for the dplyr rules
#' list_rules(category = "dplyr", details = TRUE)[, c("id", "example_bad")]
list_rules <- function(category = NULL, severity = NULL, details = FALSE) {
  if (!is.null(category)) .check_in(category, .nitro_categories, "category")
  if (!is.null(severity)) .check_in(severity, .nitro_severities, "severity")
  if (!is.logical(details) || length(details) != 1L || is.na(details)) {
    stop("`details` must be TRUE or FALSE.", call. = FALSE)
  }
  rules <- .get_rules(category = category, severity = severity)
  out <- data.frame(
    id        = vapply(rules, `[[`, character(1), "id"),
    category  = vapply(rules, `[[`, character(1), "category"),
    severity  = vapply(rules, `[[`, character(1), "severity"),
    auto_fix  = vapply(rules, `[[`, logical(1), "auto_fix"),
    message   = vapply(rules, `[[`, character(1), "message"),
    reference = vapply(rules, `[[`, character(1), "reference"),
    stringsAsFactors = FALSE
  )
  if (details) {
    out$in_loop      <- vapply(rules, function(r) isTRUE(r$in_loop), logical(1))
    out$detail       <- vapply(rules, `[[`, character(1), "detail")
    out$example_bad  <- vapply(out$id, function(i) .rule_examples[[i]][["bad"]], character(1),
                               USE.NAMES = FALSE)
    out$example_good <- vapply(out$id, function(i) .rule_examples[[i]][["good"]], character(1),
                               USE.NAMES = FALSE)
  }
  out
}
