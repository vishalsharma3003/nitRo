#' Explain a rule
#'
#' Prints everything about one rule: what it looks for, why it matters, an
#' example of code that triggers it, a better way to write that code and, for
#' rules with an automatic fix, what nitRo rewrites the example to.
#'
#' @param id A rule id, such as `"BASE001"`, as shown in a report or by
#'   [list_rules()]. Not case-sensitive.
#' @return A list with the rule's `id`, `category`, `severity`, `auto_fix`,
#'   `message`, `detail`, `reference`, `example_bad`, `example_good` and
#'   `example_fixed` (`NA` for rules without an automatic fix), invisibly.
#' @seealso [list_rules()] to see all rule ids.
#' @export
#' @examples
#' explain_rule("BASE001")
#' explain_rule("loop006")
#'
#' # The result can also be used programmatically
#' info <- explain_rule("MATH004")
#' info$example_fixed
explain_rule <- function(id) {
  if (!is.character(id) || length(id) != 1L || is.na(id)) {
    stop("`id` must be a single rule id, such as \"BASE001\".", call. = FALSE)
  }
  ids  <- vapply(.nitro_rules, `[[`, character(1), "id")
  hit  <- match(toupper(trimws(id)), ids)
  if (is.na(hit)) {
    stop(sprintf("There is no rule \"%s\". See list_rules() for all rule ids.", id),
         call. = FALSE)
  }
  rule <- .nitro_rules[[hit]]
  ex   <- .rule_examples[[rule$id]]
  fixed <- if (rule$auto_fix) {
    gsub(rule$pattern, rule$fix, ex[["bad"]], perl = TRUE)
  } else {
    NA_character_
  }

  width <- max(cli::console_width() - 2L, 40L)
  cli::cat_rule(left = paste(rule$id, "-", rule$message))
  cli::cat_line("Category: ", rule$category, "    Severity: ",
                .severity_label(rule$severity, 1L), "    Automatic fix: ",
                if (rule$auto_fix) "yes" else "no",
                if (isTRUE(rule$in_loop)) "    Only inside loops" else "")
  cli::cat_line()
  cli::cat_line(strwrap(rule$detail, width = width))
  cli::cat_line()
  cli::cat_line("Triggers the rule:")
  cli::cat_line("    ", ex[["bad"]])
  if (rule$auto_fix) {
    cli::cat_line("nitRo rewrites it to:")
    cli::cat_line("    ", fixed)
  } else {
    cli::cat_line("Better:")
    cli::cat_line("    ", ex[["good"]])
  }
  cli::cat_line()
  cli::cat_line("See: ", rule$reference)

  invisible(list(
    id            = rule$id,
    category      = rule$category,
    severity      = rule$severity,
    auto_fix      = rule$auto_fix,
    message       = rule$message,
    detail        = rule$detail,
    reference     = rule$reference,
    example_bad   = ex[["bad"]],
    example_good  = ex[["good"]],
    example_fixed = fixed
  ))
}
