# nitRo: Find and Fix Slow or Unsafe Patterns in R Code

Analyses R code for common performance problems and unsafe idioms
without running it, using a registry of pattern-matching rules that
cover base R, vector allocation, loops, 'dplyr', 'data.table', file
input and output, string handling, arithmetic and parallel processing.
Code can be checked as an expression, a string, a script, a function, a
whole folder, or from an 'RStudio' add-in. Rules whose rewrite gives
identical results, such as replacing apply(m, 1, sum) with rowSums(m),
are applied automatically. The original and rewritten code can then be
run side by side to check that their results are identical and to
compare their speed with 'microbenchmark'.

## Details

nitRo checks R code against a registry of rules for slow or unsafe
patterns, rewrites the patterns it can fix without changing the result,
and can verify and benchmark the rewrite.

## Analysing code

- [`nitro()`](https://vishalsharma3003.github.io/nitRo/reference/nitro.md):

  An expression typed directly, like `microbenchmark()`. Can verify and
  benchmark the rewrite.

- [`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md):

  Code given as a character string.

- [`nitro_file()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_file.md):

  An R script.

- [`nitro_function()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_function.md):

  A function you have already defined.

- [`nitro_dir()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_dir.md):

  Every R script in a folder or package.

- [`nitro_addin()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_addin.md):

  The code selected in RStudio, from the Addins menu.

## Using the results

[`get_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md),
[`get_findings()`](https://vishalsharma3003.github.io/nitRo/reference/get_optimised.md),
[`write_optimised()`](https://vishalsharma3003.github.io/nitRo/reference/write_optimised.md),
[`explain_rule()`](https://vishalsharma3003.github.io/nitRo/reference/explain_rule.md)
and
[`list_rules()`](https://vishalsharma3003.github.io/nitRo/reference/list_rules.md).
To benchmark your own alternatives with a check that they give the same
result, use
[`compare_code()`](https://vishalsharma3003.github.io/nitRo/reference/compare_code.md).

## Severity levels

- error_prone:

  The pattern can give wrong results or errors in some cases, for
  example `1:length(x)` when `x` is empty.

- warning:

  The pattern is measurably slower than an equivalent.

- suggestion:

  An alternative may be faster, depending on the data or the context.

- style:

  Readability or robustness; no effect on speed.

Only rules whose rewrite gives identical results are fixed
automatically; the others are reported with an explanation.

## See also

Useful links:

- <https://github.com/vishalsharma3003/nitRo>

- Report bugs at <https://github.com/vishalsharma3003/nitRo/issues>

## Author

**Maintainer**: Vishal Kumar Sharma <vishalsharma3003@gmail.com>
\[copyright holder\]
