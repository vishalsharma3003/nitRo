test_that("nitro_text() keeps comments and line numbers", {
  res <- nitro_text("# count\n\nn <- length(which(x > 0))")
  expect_s3_class(res, "nitro")
  expect_identical(res$source, "text")
  expect_identical(res$findings$line[res$findings$rule_id == "MATH004"], "3")
  expect_identical(res$optimised, c("# count", "", "n <- sum(x > 0, na.rm = TRUE)"))
  expect_null(res$verification)
})

test_that("nitro_text() accepts a vector of lines", {
  res <- nitro_text(c("a <- 1", "d <- sqrt(v^2)"))
  expect_identical(res$optimised, c("a <- 1", "d <- abs(v)"))
})

test_that("nitro_text() never runs the code", {
  res <- nitro_text("d <- sqrt(v^2); stop('must not run')")
  expect_identical(nrow(res$changes), 1L)
})

test_that("nitro_text() rejects invalid input", {
  expect_error(nitro_text(1), "character vector")
  expect_error(nitro_text("x <- ("), "not valid R code")
  expect_error(nitro_text("x", categories = "speed"), "Unknown categories")
})

test_that("nitro_function() analyses a function's source", {
  row_stats <- function(m) {
    out <- c()
    for (i in 1:nrow(m)) out <- c(out, sum(m[i, ]))
    out
  }
  res <- nitro_function(row_stats)
  expect_identical(res$source, "function row_stats")
  expect_true(all(c("BASE002", "ALLOC001") %in% res$findings$rule_id))
  fixed <- eval(parse(text = res$optimised))
  m <- matrix(1:6, nrow = 2)
  expect_identical(fixed(m), row_stats(m))
})

test_that("nitro_function() uses the source reference when there is one", {
  f <- eval(parse(text = c("function(v) {", "  # absolute values", "  sqrt(v^2)", "}"),
                  keep.source = TRUE)[[1]])
  res <- nitro_function(f)
  expect_identical(res$optimised, c("function(v) {", "  # absolute values", "  abs(v)", "}"))
})

test_that("nitro_function() rejects non-functions and primitives", {
  expect_error(nitro_function(1), "must be a function")
  expect_error(nitro_function(sum), "primitive")
})

test_that("nitro_file() analyses a script with its original line numbers", {
  path <- tempfile(fileext = ".R")
  on.exit(unlink(path))
  writeLines(c("# comment", "", "r <- apply(m, 1, sum)"), path)
  res <- nitro_file(path)
  expect_identical(res$source, path)
  expect_identical(res$findings$line[res$findings$rule_id == "LOOP006"], "3")
  expect_identical(res$optimised, c("# comment", "", "r <- rowSums(m)"))
  expect_null(res$verification)
})

test_that("nitro_file() rejects missing files, folders and invalid R code", {
  expect_error(nitro_file(tempfile()), "existing file")
  expect_error(nitro_file(tempdir()), "existing file")
  path <- tempfile(fileext = ".R")
  on.exit(unlink(path))
  writeLines("x <- (", path)
  expect_error(nitro_file(path), "not valid R code")
})
