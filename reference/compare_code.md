# Compare several ways of writing the same code

Benchmarks two or more alternative versions of some code, after checking
that they all give the same result as the first one. Pass the versions
the same way as to
[`microbenchmark::microbenchmark()`](https://rdrr.io/pkg/microbenchmark/man/microbenchmark.html):
unquoted, optionally named, wrapped in
[`{ }`](https://rdrr.io/r/base/Paren.html) when they span several lines.
Use it to test your own rewrites, including ones nitRo suggests but
cannot make automatically.

## Usage

``` r
compare_code(..., times = 100L, check = TRUE, envir = parent.frame())
```

## Arguments

- ...:

  Two or more versions of the code. Names are used as labels; unnamed
  versions are labelled with their code.

- times:

  Number of timed runs of each version.

- check:

  Logical. If `TRUE` (the default), check that every version gives the
  same result as the first before timing. If `FALSE`, time all versions
  without checking.

- envir:

  Environment the code is run in. Defaults to the environment
  `compare_code()` is called from.

## Value

An object of class `"nitro_comparison"`: a list with elements

- results:

  Data frame with one row per version and columns `expr` (label),
  `matches_first` (`TRUE`, `FALSE` or `NA` when not checked), `status`
  (`"baseline"`, `"identical"`, `"different"`, `"error"` or
  `"not checked"`), `median_ns`, `relative` (median time divided by the
  fastest median; 1 is fastest) and `message`.

- benchmark:

  The `microbenchmark` object, or `NULL` if fewer than two versions
  could be timed.

## Details

Each version is first run once in a new environment whose parent is
`envir`, with the random seed set to the same value. A version matches
the first one when every variable that both versions create is
[`identical()`](https://rdrr.io/r/base/identical.html) in the two.
Variables that only one version creates, such as a loop counter, are
ignored. If the two versions create no variable in common, the values of
their last expressions are compared instead. Versions that fail or do
not match are reported and left out of the timings. The remaining
versions are then timed with
[`microbenchmark::microbenchmark()`](https://rdrr.io/pkg/microbenchmark/man/microbenchmark.html),
again each in its own environment, so your variables are not changed.
Your own `.Random.seed` is restored afterwards.

## See also

[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
which makes and benchmarks the automatic rewrites for you.

## Examples

``` r
x <- runif(1e4)
compare_code(
  loop = {
    out <- numeric(length(x))
    for (i in seq_along(x)) out[i] <- x[i] * 2
  },
  vectorised = {
    out <- x * 2
  },
  times = 20
)
#> ── nitRo comparison ────────────────────────────────────────────────────────────
#> version     result           median  relative
#> loop        baseline        7.39 ms    277.12
#> vectorised  identical       26.7 us      1.00
#> 
#> relative = median time / fastest median (1.00 is fastest); 20 runs each.

# A version that gives a different result is reported, not timed
compare_code(
  any(x > 0.99),
  sum(x > 0.99),
  times = 10
)
#> ── nitRo comparison ────────────────────────────────────────────────────────────
#> version        result           median  relative
#> any(x > 0.99)  baseline              -         -
#> sum(x > 0.99)  different             -         -
#> 
#> sum(x > 0.99): Result differs from the first version.
```
