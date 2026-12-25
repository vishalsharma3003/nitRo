# Extract results from a nitro analysis

`get_optimised()` returns the optimised code and `get_findings()` the
findings. [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
also returns the findings, so results can be filtered, sorted or saved
like any data frame.

## Usage

``` r
get_optimised(x)

get_findings(x)

# S3 method for class 'nitro'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)

# S3 method for class 'nitro_dir'
as.data.frame(x, row.names = NULL, optional = FALSE, ...)
```

## Arguments

- x:

  An object returned by
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
  [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
  [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  or
  [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md);
  for [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  also
  [`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md).

- row.names, optional:

  Ignored; present for compatibility with the
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  generic.

- ...:

  Ignored.

## Value

`get_optimised()`: the optimised code as a character vector, one element
per line. `get_findings()` and
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html): the data
frame of findings described in
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
(with a leading `file` column for
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md)
results).

## Examples

``` r
res <- nitro(d <- sqrt(v^2), benchmark = FALSE)
get_optimised(res)
#> [1] "d <- abs(v)"
get_findings(res)[, c("rule_id", "severity", "message")]
#>   rule_id severity                         message
#> 1 MATH001  warning Use abs(x) instead of sqrt(x^2)

df <- as.data.frame(res)
df[df$auto_fix, "rule_id"]
#> [1] "MATH001"
```
