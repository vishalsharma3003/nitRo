# Find and fix slow or unsafe patterns in R code

`nitro()` takes R code the same way
[`microbenchmark::microbenchmark()`](https://rdrr.io/pkg/microbenchmark/man/microbenchmark.html)
does: write the code directly as the first argument, wrapped in
[`{ }`](https://rdrr.io/r/base/Paren.html) if it spans several lines.
The code is checked against every rule (see
[`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md))
without being run. Rules that have an automatic fix are applied to
produce an optimised version. If at least one fix was applied and
`benchmark = TRUE`, both versions are then run to confirm they give
identical results and to time them.

## Usage

``` r
nitro(
  code,
  categories = NULL,
  severities = NULL,
  benchmark = TRUE,
  times = 100L,
  envir = parent.frame()
)
```

## Arguments

- code:

  R code to analyse. Write it unquoted, as in a script; use
  [`{ }`](https://rdrr.io/r/base/Paren.html) for several lines.

- categories:

  Character vector of rule categories to check, or `NULL` (the default)
  for all. Any of `"base_safety"`, `"allocation"`, `"loop_replacement"`,
  `"dplyr"`, `"data_table"`, `"file_io"`, `"strings"`, `"math"` and
  `"parallel"`.

- severities:

  Character vector of severity levels to check, or `NULL` (the default)
  for all. Any of `"error_prone"`, `"warning"`, `"suggestion"` and
  `"style"`.

- benchmark:

  Logical. If `TRUE` (the default) and a fix was applied, run both
  versions to verify and time them. Use `FALSE` when the code cannot or
  should not be run, for example because it refers to objects that do
  not exist.

- times:

  Number of timed runs of each version. Passed to
  [`microbenchmark::microbenchmark()`](https://rdrr.io/pkg/microbenchmark/man/microbenchmark.html).

- envir:

  Environment the code is run in when `benchmark = TRUE`. Defaults to
  the environment `nitro()` is called from.

## Value

An object of class `"nitro"`: a list with elements

- original:

  Character vector: the code that was analysed.

- optimised:

  Character vector: the code after automatic fixes. The same as
  `original` if no fix applied.

- findings:

  Data frame with one row per rule that matched and columns `rule_id`,
  `category`, `severity`, `auto_fix`, `line`, `message`, `detail` and
  `reference`.

- changes:

  Data frame with one row per line changed by a fix and columns `line`,
  `rule_id`, `before` and `after`.

- verification:

  `NULL` if the code was not run, otherwise a list with `status`
  (`"identical"`, `"different"`, `"original_error"` or
  `"optimised_error"`) and `message`.

- benchmark:

  `NULL`, or the `microbenchmark` object.

- speedup:

  `NULL`, or a list with `median_original_ns`, `median_optimised_ns` and
  `speedup`, the ratio of the two medians.

- source:

  Where the code came from: `"expression"`, `"text"`, a file path, or
  `"function <name>"`.

Printing the object shows a report; see
[`print.nitro()`](https://vishalsharma3003.github.io/nitRo/reference/print.nitro.md).

## How the code is read

The expression is captured with
[`substitute()`](https://rdrr.io/r/base/substitute.html) and turned back
into text with [`deparse()`](https://rdrr.io/r/base/deparse.html).
Comments are therefore dropped and the code is re-formatted in R's
standard layout. Line numbers in the report refer to this re-formatted
code, which is stored in the `original` element of the result. To keep
comments and your own line numbers, use
[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
or
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md).

## What is run, and where

Finding patterns and rewriting code never runs it. When
`benchmark = TRUE` and at least one fix was applied, the original and
optimised code are each run once to verify the result, then `times` more
times each to benchmark them. Every run happens in a new environment
whose parent is `envir`, so the code can read your variables but does
not change them. Other side effects (writing files, printing, network
access) happen on every run, so use `benchmark = FALSE` for such code.
The random seed is reset to the same value before each verification run,
and your own `.Random.seed` is restored afterwards.

The two versions count as equivalent when the value of the last
expression and every variable the code creates are
[`identical()`](https://rdrr.io/r/base/identical.html). If the optimised
code fails or gives a different result, it is not benchmarked and the
report says so.

## See also

[`get_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md),
[`get_findings()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md)
and
[`write_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/write_optimised.md)
to use the result;
[`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
for details of a finding.

Other analysis functions:
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md),
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md),
[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md)

## Examples

``` r
# 1. Analysis only: the code refers to objects that do not exist,
#    so it is not run.
nitro({
  total <- 0
  for (i in 1:length(values)) {
    total <- total + values[i]
  }
}, benchmark = FALSE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 4 findings: 1 error-prone, 3 suggestions
#> 
#> ✖ BASE001 (line 2): Use seq_along(x) instead of 1:length(x) [fixed]
#> ℹ LOOP001 (line 2): for loop: check whether it can be vectorised or written with vapply()/lapply()
#> ℹ MATH005 (line 3): Running total in a for loop: use sum() or cumsum()
#> ℹ PAR002 (line 2): If loop iterations are slow and independent, they can run in parallel
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> total <- 0
#> for (i in seq_along(values)) {
#>     total <- total + values[i]
#> }

# 2. Analysis, automatic fixes, verification and benchmark.
m <- matrix(runif(1e4), nrow = 100)
res <- nitro({
  row_totals <- apply(m, 1, sum)
  col_means  <- apply(m, 2, mean)
}, times = 10)
res
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 2 findings: 2 warnings
#> 
#> ⚠ LOOP006 (line 1): Use rowSums(x) instead of apply(x, 1, sum) [fixed]
#> ⚠ LOOP009 (line 2): Use colMeans(x) instead of apply(x, 2, mean) [fixed]
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> row_totals <- rowSums(m)
#> col_means <- colMeans(m)
#> 
#> ── Verification ────────────────────────────────────────────────────────────────
#> ✔ The optimised code produced identical results.
#> 
#> ── Benchmark (median of 10 runs each) ──────────────────────────────────────────
#> original:  732.9 us
#> optimised: 57.1 us
#> ratio:     12.84x
get_optimised(res)
#> [1] "row_totals <- rowSums(m)" "col_means <- colMeans(m)"

# 3. Only check for patterns that can cause wrong results.
nitro(if (x == NA) x <- 0, severities = "error_prone", benchmark = FALSE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 1 finding: 1 error-prone
#> 
#> ✖ BASE004 (line 1): Use is.na(x) instead of x == NA
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
```
