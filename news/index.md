# Changelog

## nitRo 0.2.0

### Installation

- The package is now on the default `main` branch, so
  `remotes::install_github("vishalsharma3003/nitRo")` works without
  `ref = "dev"`. Before this, installing without `ref = "dev"` failed
  with “does not appear to be an R package”.
- The README has a troubleshooting table for common installation errors.

### New functions

- [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md)
  analyses code given as a string, keeping comments.
- [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md)
  analyses a function you have already defined. The optimised code is a
  full function definition.
- [`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md)
  analyses every R script in a folder and summarises the findings per
  file. Files that are not valid R code are listed, not fatal.
- [`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md)
  checks that alternative versions of some code give the same result,
  then benchmarks them.
- [`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
  prints a rule’s explanation with an example of code that triggers it
  and a better way to write it.
- [`write_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/write_optimised.md)
  saves the optimised code to a file, refusing to overwrite unless
  `overwrite = TRUE`.
- [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) methods
  return the findings.
- RStudio add-ins: **Analyse code with nitRo**
  ([`nitro_addin()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_addin.md))
  and **Apply nitRo fixes**
  ([`nitro_addin_fix()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_addin.md)).
- `list_rules(details = TRUE)` adds each rule’s explanation and
  examples.

### Rules

- Nine new rules (59 in total): `BASE009` (`seq(1, length(x))`),
  `BASE010` (`rm(list = ls())`), `BASE011`
  ([`setwd()`](https://rdrr.io/r/base/getwd.html)), `LOOP010`
  (`Reduce(rbind, x)`), `LOOP011` (`ifelse(cond, TRUE, FALSE)`),
  `DPLYR007` (consecutive
  [`filter()`](https://rdrr.io/r/stats/filter.html) calls), `DT005`
  (`as.data.frame(fread())`), `STR004` (`nchar(x) == 0`) and `MATH007`
  (`rev(sort(x))`).
- Rules about code inside loops (`ALLOC001` to `ALLOC005`, `IO004`,
  `MATH005`, `MATH006`) now use R’s parser and fire only on lines that
  are inside a `for`, `while` or `repeat` loop. Before, they fired
  whenever the code contained a loop anywhere.
- `IO004` now covers any file read inside a loop, not only Excel files.
- Matches that start inside a comment (including roxygen documentation)
  or a string literal are now ignored, both when reporting and when
  rewriting. Before, a comment such as `# avoid 1:length(x)` was
  reported as a finding.

### Documentation

- Every rule has a worked example, shown by
  [`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
  and in the new
  [`vignette("rules")`](https://vishalsharma3003.github.io/nitRo/articles/rules.md).
- The “Getting started” vignette covers every function.
- Reports name the file or function they came from and point to
  [`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md).

## nitRo 0.1.0

- First release.
- [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md)
  analyses an R expression, applies automatic fixes, and optionally
  verifies and benchmarks the result.
- [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md)
  analyses an R script without running it.
- [`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md)
  lists the 50 rules in nine categories. 13 of them rewrite code
  automatically.
- [`get_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md)
  and
  [`get_findings()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md)
  extract results; [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html) methods for `nitro`
  objects.
