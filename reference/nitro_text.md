# Analyse R code given as text

Like
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
but takes the code as a character string. Comments and line breaks are
kept exactly as given, so line numbers in the report match the text. The
code is never run, so it may refer to objects that do not exist.

## Usage

``` r
nitro_text(text, categories = NULL, severities = NULL)
```

## Arguments

- text:

  Character vector of R code. Elements are treated as separate lines; an
  element may itself contain line breaks.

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
`source` set to `"text"`.

## See also

Other analysis functions:
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md),
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md)

## Examples

``` r
code <- "
# count positive values
n <- length(which(x > 0))
if (class(x) == 'numeric') message('numbers')
"
res <- nitro_text(code)
res
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 1 finding: 1 warning
#> 
#> ⚠ MATH004 (line 3): Use sum(cond, na.rm = TRUE) instead of length(which(cond)) [fixed]
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> 
#> # count positive values
#> n <- sum(x > 0, na.rm = TRUE)
#> if (class(x) == 'numeric') message('numbers')

# The comment is kept in the optimised code:
cat(get_optimised(res), sep = "\n")
#> 
#> # count positive values
#> n <- sum(x > 0, na.rm = TRUE)
#> if (class(x) == 'numeric') message('numbers')
```
