# Getting started with nitRo

``` r

library(nitRo)
```

nitRo looks for slow or unsafe patterns in R code. It reports what it
finds, rewrites the patterns it can fix without changing the result, and
can run the original and rewritten code side by side to prove they agree
and to measure the difference. This vignette walks through each way of
using it.

## 1. Analyse a piece of code

Pass code to
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
unquoted, exactly as you would write it in a script. Wrap several lines
in [`{ }`](https://rdrr.io/r/base/Paren.html).

``` r

nitro({
  total <- 0
  for (i in 1:length(values)) {
    total <- total + values[i]
  }
}, benchmark = FALSE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 4 findings: 1 error-prone, 3 suggestions
#> 
#> ✖ BASE001 (line 2): Use seq_along(x) instead of 1:length(x) [fixed]
#> ℹ LOOP001 (line 2): for loop: check whether it can be vectorised or written with vapply()/lapply()
#> ℹ MATH005 (line 3): Running total in a for loop: use sum() or cumsum()
#> ℹ PAR002 (line 2): If loop iterations are slow and independent, they can run in parallel
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> total <- 0
#> for (i in seq_along(values)) {
#>     total <- total + values[i]
#> }
```

Each line of the report shows a severity symbol, the rule id, the line
it was found on and a short message:

| Symbol | Severity    | Meaning                                             |
|--------|-------------|-----------------------------------------------------|
| `x`    | error-prone | Can give wrong results or errors in some cases      |
| `!`    | warning     | Measurably slower than an equivalent                |
| `i`    | suggestion  | An alternative may be faster, depending on the data |
| `*`    | style       | Readability or robustness only                      |

`[fixed]` marks findings that nitRo rewrote. Here only `BASE001` has an
automatic fix. The running total (`MATH005`) is reported, but rewriting
the loop as `sum(values)` changes its structure, so that is left to you.

`benchmark = FALSE` is used because `values` does not exist, so the code
cannot be run.

## 2. Understand a finding

[`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
prints the full explanation of a rule, with an example:

``` r

explain_rule("MATH005")
#> ── MATH005 - Running total in a for loop: use sum() or cumsum() ────────────────
#> Category: math    Severity: suggestion    Automatic fix: no    Only inside loops
#> 
#> total <- total + x[i] inside a loop can usually be written as sum(x), and a
#> vector of running totals as cumsum(x). Both are implemented in C.
#> 
#> Triggers the rule:
#>     for (v in x) total <- total + v
#> Better:
#>     total <- sum(x)
#> 
#> See: ?cumsum
```

`print(result, verbose = TRUE)` shows the explanation of every finding
at once:

``` r

res <- nitro(if (class(fit) == "lm") summary(fit), benchmark = FALSE)
print(res, verbose = TRUE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 1 finding: 1 error-prone
#> 
#> ✖ BASE006 (line 1): Use inherits(x, "cls") instead of class(x) == "cls"
#>     Many objects have more than one class (for example a tibble has
#>     c("tbl_df", "tbl", "data.frame")). class(x) == "cls" then returns
#>     several values, and since R 4.2.0 using it in if() is an error.
#>     inherits(x, "cls") always returns a single TRUE or FALSE.
#>     See: ?inherits
```

## 3. Verify and benchmark a rewrite

When at least one fix is applied and `benchmark = TRUE` (the default),
[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
runs the original and the optimised code. It first runs each once and
checks that the results are identical, then times both with
`microbenchmark`.

``` r

m <- matrix(runif(250000), nrow = 500)

res <- nitro({
  row_totals <- apply(m, 1, sum)
  col_means  <- apply(m, 2, mean)
}, times = 20)
res
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 2 findings: 2 warnings
#> 
#> ⚠ LOOP006 (line 1): Use rowSums(x) instead of apply(x, 1, sum) [fixed]
#> ⚠ LOOP009 (line 2): Use colMeans(x) instead of apply(x, 2, mean) [fixed]
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> row_totals <- rowSums(m)
#> col_means <- colMeans(m)
#> 
#> ── Verification ────────────────────────────────────────────────────────────────
#> ✔ The optimised code produced identical results.
#> 
#> ── Benchmark (median of 20 runs each) ──────────────────────────────────────────
#> original:  6.68 ms
#> optimised: 1.25 ms
#> ratio:     5.35x
```

“Identical” means that the value of the last expression and every
variable the code creates are
[`identical()`](https://rdrr.io/r/base/identical.html) in the two
versions. The code runs in a new environment each time, so `row_totals`
and `col_means` are not created in your workspace:

``` r

exists("row_totals")
#> [1] FALSE
```

## 4. Use the results

``` r

get_optimised(res)
#> [1] "row_totals <- rowSums(m)" "col_means <- colMeans(m)"
get_findings(res)[, c("rule_id", "severity", "line", "auto_fix")]
#>   rule_id severity line auto_fix
#> 1 LOOP006  warning    1     TRUE
#> 2 LOOP009  warning    2     TRUE
res$speedup$speedup
#> [1] 5.351574
summary(res)
#>   error_prone       warning    suggestion         style  auto_fixable 
#>             0             2             0             0             2 
#> lines_changed 
#>             2 
#> speedup (median ratio): 5.35
```

`as.data.frame(res)` also returns the findings.

## 5. Analyse scripts, functions and folders

[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
[`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md),
[`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md)
and
[`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md)
never run the code. They keep comments, and line numbers refer to your
source.

A script:

``` r

script <- tempfile(fileext = ".R")
writeLines(c(
  "# read and clean the data",
  "d <- read.csv(\"input.csv\")",
  "d$name <- gsub(\"-\", \" \", d$name)",
  "big <- length(which(d$value > 100))"
), script)

res <- nitro_file(script)
res
#> ── nitRo report: /tmp/Rtmp97wIYq/file1b067d93d484.R ────────────────────────────
#> 4 findings: 2 warnings, 2 suggestions
#> 
#> ⚠ MATH004 (line 4): Use sum(cond, na.rm = TRUE) instead of length(which(cond)) [fixed]
#> ⚠ STR001 (line 3): Add fixed = TRUE when the pattern is a plain string [fixed]
#> ℹ DT001 (line 2): data.table::fread() reads large CSV files much faster than read.csv()
#> ℹ IO001 (line 2): If this file is read repeatedly, store it in a binary format
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> # read and clean the data
#> d <- read.csv("input.csv")
#> d$name <- gsub("-", " ", d$name, fixed = TRUE)
#> big <- sum(d$value > 100, na.rm = TRUE)
```

To keep the optimised version, write it to a file. nitRo never changes a
file unless you ask it to:

``` r

out <- tempfile(fileext = ".R")
write_optimised(res, out)
readLines(out)
#> [1] "# read and clean the data"                         
#> [2] "d <- read.csv(\"input.csv\")"                      
#> [3] "d$name <- gsub(\"-\", \" \", d$name, fixed = TRUE)"
#> [4] "big <- sum(d$value > 100, na.rm = TRUE)"
```

A function you have already defined:

``` r

row_stats <- function(m) {
  out <- c()
  for (i in 1:nrow(m)) {
    out <- c(out, sum(m[i, ]))
  }
  out
}
res <- nitro_function(row_stats)
res
#> ── nitRo report: function row_stats ────────────────────────────────────────────
#> 4 findings: 1 error-prone, 1 warning, 2 suggestions
#> 
#> ✖ BASE002 (line 4): Use seq_len(nrow(x)) instead of 1:nrow(x) [fixed]
#> ⚠ ALLOC001 (line 5): Vector grown with c() inside a loop
#> ℹ LOOP001 (line 4): for loop: check whether it can be vectorised or written with vapply()/lapply()
#> ℹ PAR002 (line 4): If loop iterations are slow and independent, they can run in parallel
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
#> 
#> ── Optimised code ──────────────────────────────────────────────────────────────
#> function (m) 
#> {
#>     out <- c()
#>     for (i in seq_len(nrow(m))) {
#>         out <- c(out, sum(m[i, ]))
#>     }
#>     out
#> }
```

The optimised code is the full function definition, so it can be turned
back into a function and checked:

``` r

row_stats2 <- eval(parse(text = get_optimised(res)))
identical(row_stats(m), row_stats2(m))
#> [1] TRUE
```

A whole folder, such as the `R/` folder of a package:

``` r

project <- file.path(tempdir(), "my-project")
dir.create(project)
invisible(file.copy(script, file.path(project, "clean.R")))
writeLines(c("for (f in files) {", "  d <- rbind(d, read.csv(f))", "}"),
           file.path(project, "load.R"))

res <- nitro_dir(project)
res
#> ── nitRo report for /tmp/Rtmp97wIYq/my-project ─────────────────────────────────
#> 2 files analysed, 10 findings (2 with an automatic fix)
#> 
#>     file error_prone warning suggestion style fixable
#>  clean.R           0       2          2     0       2
#>   load.R           0       2          4     0       0
#> 
#> ── Most frequent rules ─────────────────────────────────────────────────────────
#> DT001       2 files  data.table::fread() reads large CSV files much faster than read.csv()
#> IO001       2 files  If this file is read repeatedly, store it in a binary format
#> ALLOC002    1 file   Rows added with rbind() inside a loop
#> IO004       1 file   File read inside a loop
#> LOOP001     1 file   for loop: check whether it can be vectorised or written with vapply()/lapply()
#> MATH004     1 file   Use sum(cond, na.rm = TRUE) instead of length(which(cond))
#> PAR002      1 file   If loop iterations are slow and independent, they can run in parallel
#> STR001      1 file   Add fixed = TRUE when the pattern is a plain string
#> 
#> Use explain_rule("<id>") for details, or print(x$results[["<file>"]]) for one file.
```

`res$results` holds one report per file, and `as.data.frame(res)` gives
every finding with a `file` column.

## 6. Compare your own rewrites

Many findings can only be fixed by hand.
[`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md)
checks that your alternatives give the same result as the first version,
then times them:

``` r

x <- runif(1e5)
compare_code(
  loop = {
    out <- numeric(length(x))
    for (i in seq_along(x)) out[i] <- x[i] * 2
  },
  vectorised = {
    out <- x * 2
  },
  times = 20
)
#> ── nitRo comparison ────────────────────────────────────────────────────────────
#> version     result           median  relative
#> loop        baseline       68.75 ms    951.16
#> vectorised  identical       72.3 us      1.00
#> 
#> relative = median time / fastest median (1.00 is fastest); 20 runs each.
```

Variables that only one version creates, such as the loop counter `i`,
are ignored when the results are compared. A version that gives a
different result is reported and not timed:

``` r

compare_code(
  first_match = which(x > 0.5)[1],
  wrong       = which(x > 0.5),
  times = 10
)
#> ── nitRo comparison ────────────────────────────────────────────────────────────
#> version      result           median  relative
#> first_match  baseline              -         -
#> wrong        different             -         -
#> 
#> wrong: Result differs from the first version.
```

## 7. Choose which rules to check

Every analysis function takes `categories` and `severities`:

``` r

nitro({
  d <- read.csv("input.csv")
  if (d$flag == NA) d$flag <- FALSE
}, severities = "error_prone", benchmark = FALSE)
#> ── nitRo report ────────────────────────────────────────────────────────────────
#> 1 finding: 1 error-prone
#> 
#> ✖ BASE004 (line 2): Use is.na(x) instead of x == NA
#> 
#> print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.
```

[`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md)
lists the rules, and
[`vignette("rules", package = "nitRo")`](https://vishalsharma3003.github.io/nitRo/articles/rules.md)
shows each with an example.

## 8. RStudio

The RStudio **Addins** menu has two nitRo commands. **Analyse code with
nitRo** reports on the selected code, or on the whole file if nothing is
selected. **Apply nitRo fixes** replaces that code with the optimised
version; use **Edit \> Undo** to revert. Assign them keyboard shortcuts
under **Tools \> Modify Keyboard Shortcuts**.

## Limitations

Rules are regular expressions applied to the text of the code. Matches
that start inside a comment or a string literal are ignored, and rules
about code inside loops use R’s parser, so they fire only on lines
inside a loop. Most automatic fixes only recognise the simplest form of
a pattern, such as `apply(m, 1, sum)` where `m` is a plain variable
name. Suggestions do not know how large your data is, so advice such as
using `data.table::fread()` or running iterations in parallel only pays
off for large inputs or slow calls.
