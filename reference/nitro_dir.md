# Analyse every R script in a folder or package

Runs
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
on each R script in `path` and combines the results. Use it to review a
whole project or package at once. No code is run and no file is changed.

## Usage

``` r
nitro_dir(
  path = ".",
  recursive = TRUE,
  pattern = "\\.[Rr]$",
  categories = NULL,
  severities = NULL
)
```

## Arguments

- path:

  Folder to search. Defaults to the working directory.

- recursive:

  Logical. If `TRUE` (the default), also search sub-folders.

- pattern:

  Regular expression for the file names to include. The default matches
  files ending in `.R` or `.r`.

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

An object of class `"nitro_dir"`: a list with elements

- path:

  The folder that was searched.

- results:

  Named list of `"nitro"` objects, one per file that could be analysed,
  named by the file path relative to `path`.

- findings:

  Data frame of all findings with a leading `file` column, otherwise the
  same columns as in
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md).

- errors:

  Data frame with columns `file` and `message` for files that could not
  be parsed.

Printing the object shows a summary per file and the most frequent
rules. [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
returns the `findings` data frame.

## Details

Files that are not valid R code are skipped and listed in the `errors`
element of the result rather than stopping the whole analysis.

## See also

Other analysis functions:
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md),
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md),
[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md)

## Examples

``` r
project <- file.path(tempdir(), "nitro-example")
dir.create(file.path(project, "R"), recursive = TRUE)
writeLines("totals <- apply(m, 1, sum)", file.path(project, "R", "a.R"))
writeLines(c("for (i in 1:length(x)) {", "  out <- c(out, x[i])", "}"),
           file.path(project, "R", "b.R"))

res <- nitro_dir(project)
res
#> ── nitRo report for /tmp/RtmpypVwUB/nitro-example ──────────────────────────────
#> 2 files analysed, 5 findings (2 with an automatic fix)
#> 
#>   file error_prone warning suggestion style fixable
#>  R/a.R           0       1          0     0       1
#>  R/b.R           1       1          2     0       1
#> 
#> ── Most frequent rules ─────────────────────────────────────────────────────────
#> ALLOC001    1 file   Vector grown with c() inside a loop
#> BASE001     1 file   Use seq_along(x) instead of 1:length(x)
#> LOOP001     1 file   for loop: check whether it can be vectorised or written with vapply()/lapply()
#> LOOP006     1 file   Use rowSums(x) instead of apply(x, 1, sum)
#> PAR002      1 file   If loop iterations are slow and independent, they can run in parallel
#> 
#> Use explain_rule("<id>") for details, or print(x$results[["<file>"]]) for one file.
head(as.data.frame(res)[, c("file", "rule_id", "line")])
#>    file  rule_id line
#> 1 R/a.R  LOOP006    1
#> 2 R/b.R  BASE001    1
#> 3 R/b.R ALLOC001    2
#> 4 R/b.R  LOOP001    1
#> 5 R/b.R   PAR002    1

unlink(project, recursive = TRUE)
```
