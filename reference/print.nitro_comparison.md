# Print a code comparison

Print a code comparison

## Usage

``` r
# S3 method for class 'nitro_comparison'
print(x, ...)
```

## Arguments

- x:

  An object returned by
  [`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md).

- ...:

  Ignored.

## Value

`x`, invisibly.

## Examples

``` r
v <- runif(1000)
print(compare_code(sqrt(v^2), abs(v), times = 10))
#> ── nitRo comparison ────────────────────────────────────────────────────────────
#> version    result           median  relative
#> sqrt(v^2)  baseline        11.8 us      3.84
#> abs(v)     identical        3.1 us      1.00
#> 
#> relative = median time / fastest median (1.00 is fastest); 10 runs each.
```
