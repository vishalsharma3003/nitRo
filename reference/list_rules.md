# List the rules nitRo checks

List the rules nitRo checks

## Usage

``` r
list_rules(category = NULL, severity = NULL, details = FALSE)
```

## Arguments

- category:

  Optional character vector of categories to keep. See
  [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
  for the possible values.

- severity:

  Optional character vector of severity levels to keep.

- details:

  Logical. If `TRUE`, add the columns `in_loop`, `detail`, `example_bad`
  and `example_good`. Default `FALSE`.

## Value

A data frame with one row per rule and columns `id`, `category`,
`severity`, `auto_fix` (whether nitRo rewrites matches automatically),
`message` and `reference`. With `details = TRUE` it also has `in_loop`
(whether the rule only fires inside a loop), `detail` (the full
explanation), `example_bad` (code that triggers the rule) and
`example_good` (a better way to write it).

## See also

[`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
to print one rule in full.

## Examples

``` r
rules <- list_rules()
nrow(rules)
#> [1] 59
table(rules$category, rules$severity)
#>                   
#>                    error_prone style suggestion warning
#>   allocation                 0     0          0       5
#>   base_safety                7     4          0       0
#>   data_table                 0     0          5       0
#>   dplyr                      0     4          2       1
#>   file_io                    0     1          4       1
#>   loop_replacement           0     1          5       5
#>   math                       0     1          3       3
#>   parallel                   0     0          3       0
#>   strings                    0     1          0       3

# Rules that rewrite code automatically
rules[rules$auto_fix, c("id", "message")]
#>         id                                                             message
#> 1  BASE001                             Use seq_along(x) instead of 1:length(x)
#> 2  BASE002                           Use seq_len(nrow(x)) instead of 1:nrow(x)
#> 3  BASE003                           Use seq_len(ncol(x)) instead of 1:ncol(x)
#> 22 LOOP006                          Use rowSums(x) instead of apply(x, 1, sum)
#> 23 LOOP007                          Use colSums(x) instead of apply(x, 2, sum)
#> 24 LOOP008                        Use rowMeans(x) instead of apply(x, 1, mean)
#> 25 LOOP009                        Use colMeans(x) instead of apply(x, 2, mean)
#> 46  STR001                 Add fixed = TRUE when the pattern is a plain string
#> 47  STR002 Add fixed = TRUE to strsplit() when the separator is a plain string
#> 48  STR003                        Use paste0() instead of paste(..., sep = "")
#> 50 MATH001                                     Use abs(x) instead of sqrt(x^2)
#> 51 MATH002                 Use match(value, x) instead of which(x == value)[1]
#> 53 MATH004          Use sum(cond, na.rm = TRUE) instead of length(which(cond))

# Examples for the dplyr rules
list_rules(category = "dplyr", details = TRUE)[, c("id", "example_bad")]
#>         id                                       example_bad
#> 1 DPLYR001     df %>% group_by(g) %>% do(fit = lm(y ~ x, .))
#> 2 DPLYR002    df %>% group_by(g) %>% mutate(z = x - mean(x))
#> 3 DPLYR003 df %>% rowwise() %>% mutate(total = sum(c(a, b)))
#> 4 DPLYR004                      left_join(orders, customers)
#> 5 DPLYR005                  mutate_if(df, is.numeric, round)
#> 6 DPLYR006                summarise_at(df, vars(a, b), mean)
#> 7 DPLYR007 df %>% filter(year == 2024) %>% filter(sales > 0)
```
