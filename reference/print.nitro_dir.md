# Print a summary of a folder analysis

Print a summary of a folder analysis

## Usage

``` r
# S3 method for class 'nitro_dir'
print(x, n = 10L, ...)
```

## Arguments

- x:

  An object returned by
  [`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md).

- n:

  Maximum number of rules to list under "Most frequent rules".

- ...:

  Ignored.

## Value

`x`, invisibly.

## Examples

``` r
project <- file.path(tempdir(), "nitro-print-example")
dir.create(project)
writeLines("n <- length(which(x > 0))", file.path(project, "count.R"))
print(nitro_dir(project), n = 3)
#> ── nitRo report for /tmp/RtmpypVwUB/nitro-print-example ────────────────────────
#> 1 file analysed, 1 finding (1 with an automatic fix)
#> 
#>     file error_prone warning suggestion style fixable
#>  count.R           0       1          0     0       1
#> 
#> ── Most frequent rules ─────────────────────────────────────────────────────────
#> MATH004     1 file   Use sum(cond, na.rm = TRUE) instead of length(which(cond))
#> 
#> Use explain_rule("<id>") for details, or print(x$results[["<file>"]]) for one file.
unlink(project, recursive = TRUE)
```
