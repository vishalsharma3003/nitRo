test_that("explain_rule() describes a rule and its example", {
  out <- capture.output(info <- explain_rule("math004"))
  expect_identical(info$id, "MATH004")
  expect_true(info$auto_fix)
  expect_identical(info$example_fixed, "n <- sum(x > 0, na.rm = TRUE)")
  expect_true(any(grepl("nitRo rewrites it to", out)))

  out2 <- capture.output(info2 <- explain_rule("BASE004"))
  expect_true(is.na(info2$example_fixed))
  expect_true(any(grepl("Better:", out2)))

  out3 <- capture.output(explain_rule("ALLOC001"))
  expect_true(any(grepl("Only inside loops", out3)))
})

test_that("explain_rule() rejects unknown ids", {
  expect_error(explain_rule("XYZ999"), "no rule")
  expect_error(explain_rule(c("BASE001", "BASE002")), "single rule id")
})

test_that("as.data.frame() returns the findings", {
  res <- nitro(d <- sqrt(v^2), benchmark = FALSE)
  expect_identical(as.data.frame(res), res$findings)
})

test_that("write_optimised() writes the optimised code and protects files", {
  res <- nitro_text(c("# keep me", "avg <- apply(m, 2, mean)"))
  path <- tempfile(fileext = ".R")
  on.exit(unlink(path))
  expect_identical(write_optimised(res, path), path)
  expect_identical(readLines(path), c("# keep me", "avg <- colMeans(m)"))
  expect_error(write_optimised(res, path), "already exists")
  writeLines("old", path)
  write_optimised(res, path, overwrite = TRUE)
  expect_identical(readLines(path)[2], "avg <- colMeans(m)")
  expect_error(write_optimised(list(), path), "returned by nitro")
  expect_error(write_optimised(res, NA_character_), "single file path")
  expect_error(write_optimised(res, path, overwrite = NA), "TRUE or FALSE")
})

test_that("the add-ins analyse and replace the code in the editor", {
  replaced <- NULL
  local_mocked_bindings(
    .addin_context = function() {
      list(id = "doc", text = "# totals\nt <- apply(m, 1, sum)", range = NULL)
    },
    .addin_replace = function(ctx, text) replaced <<- text
  )
  expect_output(res <- nitro_addin(), "LOOP006")
  expect_s3_class(res, "nitro")
  expect_null(replaced)

  expect_output(nitro_addin_fix(), "LOOP006")
  expect_identical(replaced, "# totals\nt <- rowSums(m)")
})

test_that("the fix add-in leaves code without automatic fixes alone", {
  replaced <- NULL
  local_mocked_bindings(
    .addin_context = function() list(id = "doc", text = "if (x == NA) x <- 0", range = NULL),
    .addin_replace = function(ctx, text) replaced <<- text
  )
  expect_message(capture.output(nitro_addin_fix()), "nothing was changed")
  expect_null(replaced)
})

test_that("the add-ins explain that they need RStudio", {
  skip_if(requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable())
  expect_error(nitro_addin(), "RStudio")
})
