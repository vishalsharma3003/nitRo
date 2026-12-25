test_that("compare_code() times versions that give the same result", {
  x <- runif(100)
  res <- compare_code(
    loop = {
      out <- numeric(length(x))
      for (i in seq_along(x)) out[i] <- x[i] * 2
    },
    vectorised = {
      out <- x * 2
    },
    times = 5
  )
  expect_s3_class(res, "nitro_comparison")
  expect_identical(res$results$expr, c("loop", "vectorised"))
  expect_identical(res$results$status, c("baseline", "identical"))
  expect_true(all(res$results$matches_first))
  expect_s3_class(res$benchmark, "microbenchmark")
  expect_identical(nrow(res$benchmark), 10L)
  expect_identical(min(res$results$relative), 1)
})

test_that("compare_code() reports versions that differ or fail", {
  x <- c(0.1, 0.995)
  res <- compare_code(any(x > 0.99), sum(x > 0.99) > 0, sum(x > 0.99),
                      stop("boom"), times = 3)
  expect_identical(res$results$status,
                   c("baseline", "identical", "different", "error"))
  expect_identical(res$results$message[4], "boom")
  expect_true(is.na(res$results$median_ns[3]))
  expect_identical(levels(res$benchmark$expr), res$results$expr[1:2])
})

test_that("compare_code() compares returned values when no variables are shared", {
  res <- compare_code(a <- 1:3, b <- 1:3, times = 2)
  expect_identical(res$results$status[2], "identical")
  res2 <- compare_code(a <- 1:3, b <- 3:1, times = 2)
  expect_identical(res2$results$status[2], "different")
})

test_that("compare_code() can skip the check", {
  res <- compare_code(1, 2, check = FALSE, times = 2)
  expect_identical(res$results$status, c("not checked", "not checked"))
  expect_true(all(is.na(res$results$matches_first)))
})

test_that("compare_code() does not change the caller's variables", {
  out <- "unchanged"
  compare_code(out <- 1, out <- 1L * 1, times = 2)
  expect_identical(out, "unchanged")
})

test_that("compare_code() validates its arguments", {
  expect_error(compare_code(1), "at least two")
  expect_error(compare_code(1, 2, times = 0), "positive whole number")
  expect_error(compare_code(1, 2, check = NA), "`check` must be TRUE or FALSE")
  expect_error(compare_code(stop("x"), 1, times = 2), "first version failed")
  expect_error(compare_code(1, 2, envir = 1), "environment")
})

test_that("print.nitro_comparison() shows each version", {
  v <- runif(10)
  res <- compare_code(sqrt(v^2), abs(v), sum(v), times = 2)
  out <- capture.output(print(res))
  expect_true(any(grepl("sqrt\\(v\\^2\\)", out)))
  expect_true(any(grepl("different", out)))
  expect_true(any(grepl("relative", out)))
})
