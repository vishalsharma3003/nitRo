# Ignoring comments and strings ------------------------------------------------
#
# Rules are regular expressions, so on their own they would also match text
# inside comments (including roxygen documentation) and string literals. The
# helpers below find those regions so that a match is only counted when it
# starts in real code. One left-to-right scan handles quotes inside comments,
# `#` inside strings, escaped quotes, raw strings (r"(...)") and backtick
# names.

.code_token_pattern <- paste(
  "[rR][\"'](-*)\\((?s:.*?)\\)\\1[\"']",       # raw string r"(...)"
  "[rR][\"'](-*)\\[(?s:.*?)\\]\\2[\"']",       # raw string r"[...]"
  "[rR][\"'](-*)\\{(?s:.*?)\\}\\3[\"']",       # raw string r"{...}"
  "\"(?:[^\"\\\\]|\\\\[\\s\\S])*\"",           # "double-quoted"
  "'(?:[^'\\\\]|\\\\[\\s\\S])*'",              # 'single-quoted'
  "`(?:[^`\\\\]|\\\\[\\s\\S])*`",              # `backtick name` (not masked)
  "#[^\\n]*",                                  # comment
  sep = "|"
)

#' Character ranges of comments and string literals in a piece of code
#'
#' @param code A single string (lines joined with "\n").
#' @return A two-column integer matrix of start and end positions.
#' @noRd
.masked_ranges <- function(code) {
  m <- gregexpr(.code_token_pattern, code, perl = TRUE)[[1L]]
  if (m[1L] == -1L) {
    return(matrix(integer(0), ncol = 2L))
  }
  starts <- as.integer(m)
  ends   <- starts + attr(m, "match.length") - 1L
  keep   <- substr(rep(code, length(starts)), starts, starts) != "`"
  cbind(starts[keep], ends[keep])
}

#' Start and end positions of the matches of `pattern` that begin in code
#'
#' @return A two-column integer matrix (start, end); zero rows if none.
#' @noRd
.code_matches <- function(code, pattern, ranges) {
  m <- gregexpr(pattern, code, perl = TRUE)[[1L]]
  if (m[1L] == -1L) {
    return(matrix(integer(0), ncol = 2L))
  }
  starts <- as.integer(m)
  ends   <- starts + attr(m, "match.length") - 1L
  if (nrow(ranges) > 0L) {
    inside <- vapply(starts, function(s) any(s >= ranges[, 1L] & s <= ranges[, 2L]),
                     logical(1))
    starts <- starts[!inside]
    ends   <- ends[!inside]
  }
  cbind(starts, ends)
}

#' Line number of each character position
#' @noRd
.line_of <- function(code, positions) {
  newlines <- gregexpr("\n", code, fixed = TRUE)[[1L]]
  if (newlines[1L] == -1L) {
    return(rep(1L, length(positions)))
  }
  findInterval(positions - 1L, as.integer(newlines)) + 1L
}

.join_lines  <- function(lines) paste(lines, collapse = "\n")
.split_lines <- function(code) strsplit(paste0(code, "\n"), "\n", fixed = TRUE)[[1L]]
