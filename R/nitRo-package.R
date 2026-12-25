#' @keywords internal
#' @details
#' nitRo checks R code against a registry of rules for slow or unsafe
#' patterns, rewrites the patterns it can fix without changing the result,
#' and can verify and benchmark the rewrite.
#'
#' @section Analysing code:
#' \describe{
#'   \item{[nitro()]}{An expression typed directly, like
#'     `microbenchmark()`. Can verify and benchmark the rewrite.}
#'   \item{[nitro_text()]}{Code given as a character string.}
#'   \item{[nitro_file()]}{An R script.}
#'   \item{[nitro_function()]}{A function you have already defined.}
#'   \item{[nitro_dir()]}{Every R script in a folder or package.}
#'   \item{[nitro_addin()]}{The code selected in RStudio, from the
#'     Addins menu.}
#' }
#'
#' @section Using the results:
#' [get_optimised()], [get_findings()], [write_optimised()],
#' [explain_rule()] and [list_rules()]. To benchmark your own alternatives
#' with a check that they give the same result, use [compare_code()].
#'
#' @section Severity levels:
#' \describe{
#'   \item{error_prone}{The pattern can give wrong results or errors in
#'     some cases, for example `1:length(x)` when `x` is empty.}
#'   \item{warning}{The pattern is measurably slower than an equivalent.}
#'   \item{suggestion}{An alternative may be faster, depending on the data
#'     or the context.}
#'   \item{style}{Readability or robustness; no effect on speed.}
#' }
#'
#' Only rules whose rewrite gives identical results are fixed
#' automatically; the others are reported with an explanation.
"_PACKAGE"
