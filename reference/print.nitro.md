# Print a nitro report

Prints the findings, the optimised code with the lines that changed, the
verification result and the benchmark medians.

## Usage

``` r
# S3 method for class 'nitro'
print(x, verbose = FALSE, ...)
```

## Arguments

- x:

  An object returned by
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
  [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
  [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  or
  [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md).

- verbose:

  Logical. If `TRUE`, also print the explanation and a reference for
  each finding. Default `FALSE`.

- ...:

  Ignored.

## Value

`x`, invisibly.

## Examples

``` r
res <- nitro(for (i in 1:length(x)) y[i] <- x[i], benchmark = FALSE)
print(res, verbose = TRUE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 3 findings: 1 error-prone, 2 suggestions
#> 
#> ✖ BASE001 (line 1): Use seq_along(x) instead of 1:length(x) [fixed]
#>     When x is empty, 1:length(x) is c(1, 0), so the loop body runs twice
#>     with invalid indices. seq_along(x) returns integer(0) and the loop body
#>     is skipped. For non-empty x both give the same result.
#>     See: ?seq_along
#> ℹ LOOP001 (line 1): for loop: check whether it can be vectorised or written with vapply()/lapply()
#>     Many element-wise loops can be replaced by a single vectorised call
#>     (for example out <- x * 2). Where that is not possible, vapply() or
#>     purrr::map_dbl() and friends state the result type and avoid manual
#>     pre-allocation. A for loop over a pre-allocated result is not slow in
#>     itself; the gain comes from vectorisation.
#>     See: Wickham (2019) Advanced R, 2nd ed., chapter 9
#> ℹ PAR002 (line 1): If loop iterations are slow and independent, they can run in parallel
#>     Iterations that do not depend on each other can be run with
#>     foreach::foreach() and %dopar% (with a backend such as doParallel), or
#>     rewritten as future.apply::future_lapply().
#>     See: https://cran.r-project.org/package=foreach
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> for (i in seq_along(x)) y[i] <- x[i]
```
