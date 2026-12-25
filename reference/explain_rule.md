# Explain a rule

Prints everything about one rule: what it looks for, why it matters, an
example of code that triggers it, a better way to write that code and,
for rules with an automatic fix, what nitRo rewrites the example to.

## Usage

``` r
explain_rule(id)
```

## Arguments

- id:

  A rule id, such as `"BASE001"`, as shown in a report or by
  [`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md).
  Not case-sensitive.

## Value

A list with the rule's `id`, `category`, `severity`, `auto_fix`,
`message`, `detail`, `reference`, `example_bad`, `example_good` and
`example_fixed` (`NA` for rules without an automatic fix), invisibly.

## See also

[`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md)
to see all rule ids.

## Examples

``` r
explain_rule("BASE001")
#> ── BASE001 - Use seq_along(x) instead of 1:length(x) ───────────────────────────
#> Category: base_safety    Severity: error-prone    Automatic fix: yes
#> 
#> When x is empty, 1:length(x) is c(1, 0), so the loop body runs twice with
#> invalid indices. seq_along(x) returns integer(0) and the loop body is
#> skipped. For non-empty x both give the same result.
#> 
#> Triggers the rule:
#>     for (i in 1:length(x)) y[i] <- x[i]
#> nitRo rewrites it to:
#>     for (i in seq_along(x)) y[i] <- x[i]
#> 
#> See: ?seq_along
explain_rule("loop006")
#> ── LOOP006 - Use rowSums(x) instead of apply(x, 1, sum) ────────────────────────
#> Category: loop_replacement    Severity: warning    Automatic fix: yes
#> 
#> rowSums() is implemented in C. Measured about 3x faster on a 1000 x 1000
#> matrix, with identical results.
#> 
#> Triggers the rule:
#>     totals <- apply(m, 1, sum)
#> nitRo rewrites it to:
#>     totals <- rowSums(m)
#> 
#> See: ?rowSums

# The result can also be used programmatically
info <- explain_rule("MATH004")
#> ── MATH004 - Use sum(cond, na.rm = TRUE) instead of length(which(cond)) ────────
#> Category: math    Severity: warning    Automatic fix: yes
#> 
#> Both count the TRUE values of a logical vector, ignoring NA. sum() does not
#> build the vector of positions. Measured about 8x faster on 1e6 values.
#> 
#> Triggers the rule:
#>     n <- length(which(x > 0))
#> nitRo rewrites it to:
#>     n <- sum(x > 0, na.rm = TRUE)
#> 
#> See: ?sum
info$example_fixed
#> [1] "n <- sum(x > 0, na.rm = TRUE)"
```
