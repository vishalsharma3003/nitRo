#' RStudio add-ins
#'
#' nitRo adds two commands to the RStudio **Addins** menu. Both work on the
#' code selected in the editor, or on the whole file if nothing is selected.
#'
#' * **Analyse code with nitRo** (`nitro_addin()`) prints a report in the
#'   console. Your code is not changed or run.
#' * **Apply nitRo fixes** (`nitro_addin_fix()`) replaces the code with the
#'   optimised version and prints the report. Only rules with an automatic
#'   fix change the code; comments and layout are kept. Use RStudio's
#'   **Undo** to revert.
#'
#' You can bind either command to a keyboard shortcut in RStudio under
#' **Tools > Modify Keyboard Shortcuts**. Both need the `rstudioapi` package
#' and must be run from RStudio.
#'
#' @return The `"nitro"` object for the analysed code, invisibly.
#' @seealso [nitro_text()], which does the analysis.
#' @name nitro_addin
#' @export
#' @examples
#' if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) &&
#'     rstudioapi::isAvailable()) {
#'   nitro_addin()
#' }
nitro_addin <- function() {
  ctx <- .addin_context()
  res <- nitro_text(ctx$text)
  print(res)
  invisible(res)
}

#' @rdname nitro_addin
#' @export
nitro_addin_fix <- function() {
  ctx <- .addin_context()
  res <- nitro_text(ctx$text)
  if (nrow(res$changes) == 0L) {
    print(res)
    message("No automatic fixes apply to this code; nothing was changed.")
    return(invisible(res))
  }
  .addin_replace(ctx, paste(res$optimised, collapse = "\n"))
  print(res)
  invisible(res)
}

.addin_context <- function() {
  if (!requireNamespace("rstudioapi", quietly = TRUE) || !rstudioapi::isAvailable()) {
    stop("The nitRo add-ins must be run from RStudio with the 'rstudioapi' ",
         "package installed.", call. = FALSE)
  }
  ctx <- rstudioapi::getSourceEditorContext()
  sel <- ctx$selection[[1L]]
  if (nzchar(sel$text)) {
    list(id = ctx$id, text = sel$text, range = sel$range)
  } else {
    n <- length(ctx$contents)
    list(
      id    = ctx$id,
      text  = paste(ctx$contents, collapse = "\n"),
      range = rstudioapi::document_range(
        rstudioapi::document_position(1, 1),
        rstudioapi::document_position(n, nchar(ctx$contents[n]) + 1)
      )
    )
  }
}

.addin_replace <- function(ctx, text) {
  rstudioapi::modifyRange(ctx$range, text, id = ctx$id)
}
