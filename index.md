# nitRo

nitRo finds slow or unsafe patterns in R code and rewrites the ones it
can fix without changing the result. You can give it a piece of code, a
script, a function, a whole project folder, or the code selected in
RStudio. When it rewrites code, it can run both versions to prove the
results are identical and show how much faster the new one is.

## Installation

nitRo is not on CRAN yet. Install it from GitHub:

``` r

install.packages("remotes")
remotes::install_github("vishalsharma3003/nitRo")
```

`devtools::install_github()` works the same way. nitRo needs R 4.1.0 or
later and installs two other packages, `cli` and `microbenchmark`.

To also install the vignettes (the long-form guides), add
`build_vignettes = TRUE`. This needs the `knitr` and `rmarkdown`
packages and Pandoc, which comes with RStudio:

``` r

remotes::install_github("vishalsharma3003/nitRo", build_vignettes = TRUE)
vignette("nitRo")
```

If installation fails:

| Error message | Fix |
|----|----|
| `does not appear to be an R package (no DESCRIPTION)` | Until 25 December 2026 the package was only on the `dev` branch, so this error appeared without `ref = "dev"`. It is now on the default branch; run the command again. |
| `pandoc version 1.12.3 or higher is required` | Leave out `build_vignettes = TRUE`, or run the command inside RStudio. |
| `package 'microbenchmark' is not available` | Run `install.packages(c("cli", "microbenchmark"))` first. |
| `HTTP error 403` / rate limit | Wait an hour, or set a GitHub token with `usethis::create_github_token()`. |

## Quick start

``` r

library(nitRo)

m <- matrix(runif(1e6), nrow = 1000)

nitro({
  row_totals <- apply(m, 1, sum)
  col_means  <- apply(m, 2, mean)
  n_big      <- length(which(m > 0.9))
}, times = 20)
```

    -- nitRo report ------------------------------------------------------------
    3 findings: 3 warnings

    ! LOOP006 (line 1): Use rowSums(x) instead of apply(x, 1, sum) [fixed]
    ! LOOP009 (line 2): Use colMeans(x) instead of apply(x, 2, mean) [fixed]
    ! MATH004 (line 3): Use sum(cond, na.rm = TRUE) instead of length(which(cond)) [fixed]

    print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.

    -- Optimised code ----------------------------------------------------------
    row_totals <- rowSums(m)
    col_means <- colMeans(m)
    n_big <- sum(m > 0.9, na.rm = TRUE)

    -- Verification ------------------------------------------------------------
    v The optimised code produced identical results.

    -- Benchmark (median of 20 runs each) --------------------------------------
    original:  20.22 ms
    optimised: 5.98 ms
    ratio:     3.38x

Timings come from one run on one machine and will differ on yours.

[`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
takes code the same way `microbenchmark()` does: unquoted, with
[`{ }`](https://rdrr.io/r/base/Paren.html) around several lines. Use
`benchmark = FALSE` when the code refers to objects that do not exist,
or should not be run.

Not every finding can be fixed automatically. Those are reported with an
explanation and left for you to change:

``` r

nitro({
  out <- c()
  for (i in 1:length(x)) {
    out <- c(out, x[i] * 2)
  }
}, benchmark = FALSE)
```

    -- nitRo report ------------------------------------------------------------
    4 findings: 1 error-prone, 1 warning, 2 suggestions

    x BASE001 (line 2): Use seq_along(x) instead of 1:length(x) [fixed]
    ! ALLOC001 (line 3): Vector grown with c() inside a loop
    i LOOP001 (line 2): for loop: check whether it can be vectorised or written with vapply()/lapply()
    i PAR002 (line 2): If loop iterations are slow and independent, they can run in parallel

    print(x, verbose = TRUE) or explain_rule("<id>") explains each finding.

    -- Optimised code ----------------------------------------------------------
    out <- c()
    for (i in seq_along(x)) {
        out <- c(out, x[i] * 2)
    }

To understand a finding, ask for the rule:

``` r

explain_rule("BASE001")
```

    -- BASE001 - Use seq_along(x) instead of 1:length(x) -----------------------
    Category: base_safety    Severity: error-prone    Automatic fix: yes

    When x is empty, 1:length(x) is c(1, 0), so the loop body runs twice with
    invalid indices. seq_along(x) returns integer(0) and the loop body is
    skipped. For non-empty x both give the same result.

    Triggers the rule:
        for (i in 1:length(x)) y[i] <- x[i]
    nitRo rewrites it to:
        for (i in seq_along(x)) y[i] <- x[i]

    See: ?seq_along

## Check your own scripts, functions and projects

These functions never run your code, so it may refer to data you do not
have loaded. They keep your comments, and line numbers match your
source.

``` r

nitro_file("analysis.R")            # one script
nitro_function(my_function)         # a function you have defined
nitro_text("n <- length(which(x))") # code in a string
nitro_dir("R")                      # every script in a folder, e.g. a package
```

Save the optimised version of a script with
[`write_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/write_optimised.md).
nitRo never changes a file unless you call it:

``` r

res <- nitro_file("analysis.R")
write_optimised(res, "analysis_optimised.R")
```

## Compare your own rewrites

[`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md)
checks that alternative versions give the same result, then benchmarks
them:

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
```

    -- nitRo comparison --------------------------------------------------------
    version     result           median  relative
    loop        baseline       41.85 ms    406.96
    vectorised  identical      102.8 us      1.00

    relative = median time / fastest median (1.00 is fastest); 20 runs each.

Versions that give a different result, or fail, are reported and not
timed.

## RStudio add-ins

After installing, the RStudio **Addins** menu has two commands. Both
work on the selected code, or on the whole file if nothing is selected.

- **Analyse code with nitRo** prints a report in the console.
- **Apply nitRo fixes** replaces the code with the optimised version.
  Use **Edit \> Undo** to revert.

You can give either one a keyboard shortcut under **Tools \> Modify
Keyboard Shortcuts**.

## Functions

| Function | What it does |
|----|----|
| `nitro(code)` | Analyse an expression; verify and benchmark the automatic fixes |
| `nitro_text(text)` | Analyse code given as a string |
| `nitro_file(path)` | Analyse an R script |
| `nitro_function(fun)` | Analyse a function you have defined |
| `nitro_dir(path)` | Analyse every R script in a folder |
| `compare_code(...)` | Check that alternatives give the same result, then benchmark them |
| `explain_rule(id)` | Explain a rule, with an example |
| [`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md) | Data frame of all rules; `details = TRUE` adds explanations and examples |
| `get_optimised(x)`, `get_findings(x)` | Extract the optimised code or the findings |
| `write_optimised(x, path)` | Save the optimised code to a file |
| [`nitro_addin()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_addin.md), [`nitro_addin_fix()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_addin.md) | The RStudio add-ins |

## Rules

nitRo has 59 rules in nine categories. 13 of them rewrite code
automatically.
[`vignette("rules", package = "nitRo")`](https://vishalsharma3003.github.io/nitRo/articles/rules.md)
lists every rule with an example.

| Category | Rules | Auto-fix | Examples of what it finds |
|----|----|----|----|
| `base_safety` | 11 | 3 | `1:length(x)`, `x == NA`, `class(x) == "lm"`, `T`/`F`, [`setwd()`](https://rdrr.io/r/base/getwd.html) |
| `allocation` | 5 | 0 | `x <- c(x, v)` or [`rbind()`](https://rdrr.io/r/base/cbind.html) inside a loop |
| `loop_replacement` | 11 | 4 | `apply(m, 1, sum)`, [`sapply()`](https://rdrr.io/r/base/lapply.html), `Reduce(rbind, ...)` |
| `dplyr` | 7 | 0 | `do()`, `rowwise()`, joins without `by`, consecutive [`filter()`](https://rdrr.io/r/stats/filter.html) |
| `data_table` | 5 | 0 | [`read.csv()`](https://rdrr.io/r/utils/read.table.html), [`write.csv()`](https://rdrr.io/r/utils/write.table.html), [`merge()`](https://rdrr.io/r/base/merge.html), `x[order(...), ]` |
| `file_io` | 6 | 0 | files read inside a loop, CSV for intermediate data, [`load()`](https://rdrr.io/r/base/load.html) |
| `strings` | 4 | 3 | `gsub("a", "b", x)` without `fixed = TRUE`, `nchar(x) == 0` |
| `math` | 7 | 3 | `sqrt(x^2)`, `which(x == v)[1]`, `length(which(x))` |
| `parallel` | 3 | 0 | independent [`lapply()`](https://rdrr.io/r/base/lapply.html), `for` and `map()` calls |

Each rule has a severity:

- **error-prone**: can give wrong results or errors in some cases.
- **warning**: measurably slower than an equivalent.
- **suggestion**: an alternative may be faster, depending on the data.
- **style**: readability or robustness only.

A rule rewrites code only if the rewrite gives identical results for the
code it matches. The test suite runs every automatic rewrite against the
original and compares the results with
[`identical()`](https://rdrr.io/r/base/identical.html).

## What nitRo runs

Finding and rewriting patterns never runs your code. Only two functions
run code:

- [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md),
  when `benchmark = TRUE` (the default) and at least one fix was
  applied. It runs the original and optimised code once each to verify
  the result, then `times` times each to benchmark them.
- [`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md),
  which runs each version once to check it and then `times` times to
  benchmark it.

Each run happens in a new environment whose parent is the calling
environment, so the code can read your variables but cannot overwrite
them. Side effects such as writing files happen on every run.

## Limitations

- Rules are regular expressions applied to the text of the code. They
  can match text inside a string literal, and most automatic fixes only
  recognise the simplest form of a pattern: `apply(m, 1, sum)` is fixed,
  but `apply(m[, -1], 1, sum)` is not recognised.
- Rules for code inside loops use R’s parser to find loop bodies, so
  they only fire on lines that really are inside a loop.
- [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
  reformats the expression with
  [`deparse()`](https://rdrr.io/r/base/deparse.html), so comments are
  dropped. Use
  [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
  [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  or
  [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md)
  to keep them.
- Suggestions do not know how big your data is. Advice such as using
  `data.table::fread()` or parallel processing pays off only for large
  inputs or slow calls.

## Licence

MIT © Vishal Kumar Sharma
