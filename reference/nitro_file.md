# Analyse an R script

Like
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
but reads the code from a file. The file is analysed as written, so
comments are kept and line numbers match the file. The code is never run
and the file is not changed. To save the optimised version, use
[`write_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/write_optimised.md).

## Usage

``` r
nitro_file(path, categories = NULL, severities = NULL)
```

## Arguments

- path:

  Path to an R script.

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
`source` set to `path`.

## See also

Other analysis functions:
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md),
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md),
[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md)

## Examples

``` r
path <- tempfile(fileext = ".R")
writeLines(c(
  "# summarise each row",
  "row_totals <- apply(m, 1, sum)",
  "if (class(df) == \"data.frame\") message(\"ok\")"
), path)

res <- nitro_file(path)
res
#> ── nitRo report: /tmp/RtmpypVwUB/file195a4cd32768.R ────────────────────────────
#> 2 findings: 1 error-prone, 1 warning
#> 
#> ✖ BASE006 (line 3): Use inherits(x, "cls") instead of class(x) == "cls"
#> ⚠ LOOP006 (line 2): Use rowSums(x) instead of apply(x, 1, sum) [fixed]
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> # summarise each row
#> row_totals <- rowSums(m)
#> if (class(df) == "data.frame") message("ok")
unlink(path)
```
