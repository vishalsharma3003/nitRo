# Analyse an existing R function

Checks the source code of a function you have already defined. If the
function still has its source reference (the default for functions you
define in an interactive session or with
[`source()`](https://rdrr.io/r/base/source.html)), the code is analysed
as you wrote it, comments included. Otherwise the deparsed code is used.
Line 1 is the line with `function`. The function is never called.

## Usage

``` r
nitro_function(fun, categories = NULL, severities = NULL)
```

## Arguments

- fun:

  A function, for example `my_function` (without quotes or parentheses).

- categories:

  Character vector of rule categories to check, or `NULL` (the default)
  for all. Any of `"base_safety"`, `"allocation"`, `"loop_replacement"`,
  `"dplyr"`, `"data_table"`, `"file_io"`, `"strings"`, `"math"` and
  `"parallel"`.

- severities:

  Character vector of severity levels to check, or `NULL` (the default)
  for all. Any of `"error_prone"`, `"warning"`, `"suggestion"` and
  `"style"`.

## Value

An object of class `"nitro"`, as described in
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
with `verification`, `benchmark` and `speedup` set to `NULL` and
`source` set to `"function <name>"`.

## Details

The optimised code returned by
[`get_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md)
is the full function definition. To use it, assign it to a name, for
example `f2 <- eval(parse(text = get_optimised(res)))`.

## See also

Other analysis functions:
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md),
[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md)

## Examples

``` r
row_stats <- function(m) {
  out <- c()
  for (i in 1:nrow(m)) {
    out <- c(out, sum(m[i, ]))
  }
  out
}
res <- nitro_function(row_stats)
res
#> ── nitRo report: function row_stats ────────────────────────────────────────────
#> 4 findings: 1 error-prone, 1 warning, 2 suggestions
#> 
#> ✖ BASE002 (line 4): Use seq_len(nrow(x)) instead of 1:nrow(x) [fixed]
#> ⚠ ALLOC001 (line 5): Vector grown with c() inside a loop
#> ℹ LOOP001 (line 4): for loop: check whether it can be vectorised or written with vapply()/lapply()
#> ℹ PAR002 (line 4): If loop iterations are slow and independent, they can run in parallel
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> function (m) 
#> {
#>     out <- c()
#>     for (i in seq_len(nrow(m))) {
#>         out <- c(out, sum(m[i, ]))
#>     }
#>     out
#> }

# Turn the optimised code back into a function
row_stats2 <- eval(parse(text = get_optimised(res)))
m <- matrix(1:6, nrow = 2)
identical(row_stats(m), row_stats2(m))
#> [1] TRUE
```
