# Expected rewrite of the `bad` example for every rule with an automatic fix.
expected_fixes <- c(
  BASE001 = "for (i in seq_along(x)) y[i] <- x[i]",
  BASE002 = "for (i in seq_len(nrow(df))) print(df[i, ])",
  BASE003 = "for (j in seq_len(ncol(m))) print(m[, j])",
  LOOP006 = "totals <- rowSums(m)",
  LOOP007 = "totals <- colSums(m)",
  LOOP008 = "avg <- rowMeans(m)",
  LOOP009 = "avg <- colMeans(m)",
  STR001  = "clean <- gsub(\"-\", \" \", x, fixed = TRUE)",
  STR002  = "parts <- strsplit(x, \"_\", fixed = TRUE)",
  STR003  = "id <- paste0(\"ID\", n)",
  MATH001 = "d <- abs(v)",
  MATH002 = "i <- match(target, ids)",
  MATH004 = "n <- sum(x > 0, na.rm = TRUE)"
)

rule_ids <- vapply(.nitro_rules, `[[`, character(1), "id")

fires <- function(id, code) {
  id %in% .analyse(strsplit(code, "\n", fixed = TRUE)[[1]])$rule_id
}

test_that("every rule has a worked example", {
  expect_setequal(names(.rule_examples), rule_ids)
  for (ex in .rule_examples) {
    expect_named(ex, c("bad", "good"))
  }
})

for (id in rule_ids) {
  local({
    ex <- .rule_examples[[id]]
    test_that(paste(id, "fires on its bad example and not on its good one"), {
      expect_true(fires(id, ex[["bad"]]))
      expect_false(fires(id, ex[["good"]]))
    })
  })
}

test_that("every auto-fix rule rewrites its example as expected", {
  auto <- rule_ids[vapply(.nitro_rules, `[[`, logical(1), "auto_fix")]
  expect_setequal(names(expected_fixes), auto)
  for (id in auto) {
    rule <- .nitro_rules[[match(id, rule_ids)]]
    out  <- gsub(rule$pattern, rule$fix, .rule_examples[[id]][["bad"]], perl = TRUE)
    expect_identical(out, expected_fixes[[id]], label = id)
  }
})

test_that("rule registry is well formed", {
  expect_false(anyDuplicated(rule_ids) > 0)
  for (rule in .nitro_rules) {
    expect_true(rule$category %in% .nitro_categories, label = rule$id)
    expect_true(rule$severity %in% .nitro_severities, label = rule$id)
    expect_identical(rule$auto_fix, !is.na(rule$fix), label = rule$id)
    expect_true(is.logical(rule$in_loop) && length(rule$in_loop) == 1L, label = rule$id)
    expect_true(nzchar(rule$message) && nzchar(rule$detail), label = rule$id)
    expect_silent(grepl(rule$pattern, "x", perl = TRUE))
  }
})

test_that("patterns that need special handling are matched correctly", {
  # BASE002/BASE003 keep balanced parentheses in the argument
  expect_identical(
    .rewrite("for (j in 1:ncol(m[, -1])) m[, j]",
             .analyse("for (j in 1:ncol(m[, -1])) m[, j]"))$code,
    "for (j in seq_len(ncol(m[, -1]))) m[, j]"
  )
  # BASE007 ignores T and F inside strings and after $
  expect_false(fires("BASE007", "y <- c(\"T\", \"F\"); df$T"))
  # STR001 leaves patterns with regular-expression characters alone
  expect_false(fires("STR001", "gsub(\"a.\", \"b\", x)"))
  expect_false(fires("STR001", "gsub(\"a\", \"b\", x, perl = TRUE)"))
  # DPLYR007 also matches the nested form produced by the native pipe
  expect_true(fires("DPLYR007", "filter(filter(df, a > 1), b < 2)"))
  # LOOP011 handles nested calls in the condition
  expect_true(fires("LOOP011", "ifelse(is.na(mean(x)), TRUE, FALSE)"))
  expect_false(fires("LOOP011", "ifelse(x > 1, \"yes\", \"no\")"))
})

test_that("loop rules only fire inside loops", {
  outside <- .analyse(c("out <- c(out, 1)", "for (i in x) print(i)"))
  expect_false("ALLOC001" %in% outside$rule_id)

  inside <- .analyse(c("for (i in x) {", "  out <- c(out, i)", "}"))
  expect_identical(inside$line[inside$rule_id == "ALLOC001"], "2")

  repeat_loop <- .analyse(c("repeat {", "  d <- read.csv(f)", "  break", "}"))
  expect_true("IO004" %in% repeat_loop$rule_id)
  expect_identical(.loop_lines("x <- ("), integer(0))
  expect_identical(.loop_lines(c("x <- 1", "y <- 2")), integer(0))
})

test_that("auto-fixes give identical results when run", {
  set.seed(42)
  env <- new.env()
  env$m <- matrix(runif(200), nrow = 20)
  env$v <- c(-2.5, 0, 3, NA)
  env$x <- c(-1, 2, NA, 4)
  env$ids <- c(5L, 3L, 9L, 3L)
  env$target <- 3L
  env$s <- c("a_b", "ca_ab", NA, "")
  pairs <- list(
    c("apply(m, 1, sum)", "rowSums(m)"),
    c("apply(m, 2, sum)", "colSums(m)"),
    c("apply(m, 1, mean)", "rowMeans(m)"),
    c("apply(m, 2, mean)", "colMeans(m)"),
    c("sqrt(v^2)", "abs(v)"),
    c("which(ids == target)[1]", "match(target, ids)"),
    c("which(ids == 7L)[1]", "match(7L, ids)"),
    c("length(which(x > 0))", "sum(x > 0, na.rm = TRUE)"),
    c("gsub(\"a\", \"_\", s)", "gsub(\"a\", \"_\", s, fixed = TRUE)"),
    c("grepl(\"a\", s)", "grepl(\"a\", s, fixed = TRUE)"),
    c("strsplit(s, \"_\")", "strsplit(s, \"_\", fixed = TRUE)"),
    c("paste(\"a\", s, sep = \"\")", "paste0(\"a\", s)")
  )
  for (p in pairs) {
    expect_identical(
      eval(parse(text = p[2]), env), eval(parse(text = p[1]), env),
      label = p[2], expected.label = p[1]
    )
  }
})

test_that("matches inside comments and strings are ignored", {
  analyse <- function(code) .analyse(strsplit(code, "\n", fixed = TRUE)[[1]])
  expect_identical(nrow(analyse("x <- \"for (i in 1:length(y))\" # 1:length(z)")), 0L)
  expect_identical(nrow(analyse("#' @examples\n#' apply(m, 1, sum)")), 0L)
  expect_identical(nrow(analyse("s <- r\"(1:length(x))\"")), 0L)
  expect_identical(nrow(analyse("s <- 'it\\'s 1:length(x)'")), 0L)

  # A `#` inside a string does not start a comment
  expect_true("MATH001" %in% analyse("msg <- \"use #\"; d <- sqrt(v^2)")$rule_id)
  # A quote inside a comment does not start a string
  expect_true("BASE001" %in% analyse("# it's\ny <- 1:length(x)")$rule_id)
  # Backtick names are code, not strings
  expect_true("MATH001" %in% analyse("`odd # name` <- 1; z <- sqrt(v^2)")$rule_id)
  # A comment does not satisfy an `exclude` pattern
  expect_true("DPLYR002" %in% analyse("df %>% group_by(g) %>% mutate(z = 1) # ungroup()")$rule_id)
})

test_that("rewrites leave comments and strings unchanged", {
  lines <- c("# avg <- apply(m, 2, mean)",
             "avg <- apply(m, 2, mean) # was apply(m, 2, mean)",
             "a <- \"multi", "line 1:length(q)\"", "b <- 1:length(w)")
  out <- .rewrite(lines, .analyse(lines))
  expect_identical(out$code, c("# avg <- apply(m, 2, mean)",
                               "avg <- colMeans(m) # was apply(m, 2, mean)",
                               "a <- \"multi", "line 1:length(q)\"",
                               "b <- seq_along(w)"))
  expect_identical(out$changes$line, c(5L, 2L))
})

test_that("line helpers handle edge cases", {
  expect_identical(.split_lines(.join_lines(c("a", "", ""))), c("a", "", ""))
  expect_identical(.line_of("abc", 2L), 1L)
  expect_identical(.line_of("a\nb\nc", c(1L, 3L, 5L)), 1:3)
  expect_identical(nrow(.masked_ranges("x <- 1")), 0L)
})
