# Summarise a nitro analysis

Summarise a nitro analysis

## Usage

``` r
# S3 method for class 'nitro'
summary(object, ...)
```

## Arguments

- object:

  An object returned by
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
  [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
  [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  or
  [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md).

- ...:

  Ignored.

## Value

A named integer vector (returned invisibly) with the number of findings
per severity level, the number of findings with an automatic fix and the
number of changed lines. It is also printed.

## Examples

``` r
res <- nitro({
  n <- length(which(flags))
  s <- sapply(items, length)
}, benchmark = FALSE)
summary(res)
#>   error_prone       warning    suggestion         style  auto_fixable 
#>             0             1             2             0             1 
#> lines_changed 
#>             1 
```
