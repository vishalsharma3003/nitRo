# Save the optimised code to a file

Writes the optimised code from a nitro analysis to a file. Nothing is
written unless you call this function; nitRo never changes your files on
its own.

## Usage

``` r
write_optimised(x, path, overwrite = FALSE)
```

## Arguments

- x:

  An object returned by
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
  [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
  [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  or
  [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md).

- path:

  File to write to.

- overwrite:

  Logical. If `FALSE` (the default), stop with an error when `path`
  already exists. Set to `TRUE` to replace the file, for example to
  write the optimised version over the script you analysed.

## Value

`path`, invisibly.

## Examples

``` r
script <- tempfile(fileext = ".R")
writeLines(c("# column means", "avg <- apply(m, 2, mean)"), script)

res <- nitro_file(script)
out <- tempfile(fileext = ".R")
write_optimised(res, out)
readLines(out)
#> [1] "# column means"     "avg <- colMeans(m)"

unlink(c(script, out))
```
