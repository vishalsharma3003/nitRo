make_project <- function() {
  root <- tempfile("nitro-dir-")
  dir.create(file.path(root, "R"), recursive = TRUE)
  writeLines("totals <- apply(m, 1, sum)", file.path(root, "R", "a.R"))
  writeLines(c("for (i in 1:length(x)) {", "  out <- c(out, x[i])", "}"),
             file.path(root, "R", "b.R"))
  writeLines("y <- 1", file.path(root, "clean.R"))
  writeLines("x <- (", file.path(root, "broken.R"))
  writeLines("not R", file.path(root, "notes.txt"))
  root
}

test_that("nitro_dir() analyses every R script and combines the findings", {
  root <- make_project()
  on.exit(unlink(root, recursive = TRUE))
  res <- nitro_dir(root)
  expect_s3_class(res, "nitro_dir")
  expect_setequal(names(res$results), c("R/a.R", "R/b.R", "clean.R"))
  expect_identical(names(res$findings)[1], "file")
  expect_true(all(c("LOOP006", "BASE001", "ALLOC001") %in% res$findings$rule_id))
  expect_identical(res$findings$file[res$findings$rule_id == "LOOP006"], "R/a.R")
  expect_identical(res$errors$file, "broken.R")
  expect_match(res$errors$message, "not valid R code")
  expect_identical(as.data.frame(res), res$findings)
})

test_that("nitro_dir() respects recursive, pattern and filters", {
  root <- make_project()
  on.exit(unlink(root, recursive = TRUE))
  top <- nitro_dir(root, recursive = FALSE)
  expect_identical(names(top$results), "clean.R")
  only_a <- nitro_dir(root, pattern = "^a\\.R$")
  expect_identical(names(only_a$results), "R/a.R")
  safety <- nitro_dir(root, categories = "base_safety")
  expect_identical(unique(safety$findings$category), "base_safety")
})

test_that("nitro_dir() handles folders without findings or files", {
  root <- tempfile("nitro-empty-")
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE))
  expect_error(nitro_dir(root), "No files")
  writeLines("y <- 1", file.path(root, "ok.R"))
  res <- nitro_dir(root)
  expect_identical(nrow(res$findings), 0L)
  expect_output(print(res), "0 findings")
  expect_error(nitro_dir(file.path(root, "missing")), "existing folder")
})

test_that("print.nitro_dir() shows files, rules and parse errors", {
  root <- make_project()
  on.exit(unlink(root, recursive = TRUE))
  res <- nitro_dir(root)
  out <- capture.output(print(res, n = 2))
  expect_true(any(grepl("3 files analysed", out)))
  expect_true(any(grepl("Most frequent rules", out)))
  expect_true(any(grepl("broken.R", out)))
})
