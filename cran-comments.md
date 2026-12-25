## Submission

This is a new submission.

## Test environments

<!-- Replace with the results of the runs listed in RELEASING.md before
     submitting. -->

## R CMD check results

<!-- Paste the summary line from each run, e.g. 0 errors | 0 warnings | 1 note -->

* The expected NOTE on a first submission is "New submission".

## Notes for the reviewer

* Pattern matching and rewriting never evaluate user code. Code is
  evaluated only by `nitro()` (when `benchmark = TRUE` and a rewrite was
  applied) and by `compare_code()`. Each evaluation happens in a new child
  environment, and the user's `.Random.seed` is restored afterwards.
* `write_optimised()` is the only function that writes a file, and only to
  the path the user gives; it refuses to overwrite an existing file unless
  `overwrite = TRUE`. Examples and tests write only to `tempdir()`.
* The RStudio add-in examples run only when `interactive()` and RStudio are
  available.
* Examples that evaluate code use small inputs and `times = 10` or fewer
  runs, so each finishes in well under a second.
