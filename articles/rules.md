# Rule reference

This page lists every rule nitRo checks, generated from the package
itself, so it always matches the installed version. There are 59 rules,
13 of which rewrite code automatically.

For each rule you see what it looks for, why, code that triggers it and
a better way to write it. In R, `explain_rule("<id>")` prints the same
information, and `list_rules(details = TRUE)` returns it as a data
frame.

**Severity**: *error-prone* patterns can give wrong results or errors;
*warning* patterns are measurably slower than an equivalent;
*suggestion* means an alternative may be faster depending on the data;
*style* is about readability or robustness. **Auto-fix**: nitRo rewrites
the pattern for you, because the rewrite gives identical results.
**Inside loops only**: the rule fires only on lines inside a `for`,
`while` or `repeat` loop.

## Base R safety

### BASE001: Use seq_along(x) instead of 1:length(x)

*error-prone, auto-fix*

When x is empty, 1:length(x) is c(1, 0), so the loop body runs twice
with invalid indices. seq_along(x) returns integer(0) and the loop body
is skipped. For non-empty x both give the same result.

``` r

# Triggers the rule
for (i in 1:length(x)) y[i] <- x[i]

# Better
for (i in seq_along(x)) y[i] <- x[i]
```

See: ?seq_along

### BASE002: Use seq_len(nrow(x)) instead of 1:nrow(x)

*error-prone, auto-fix*

When x has zero rows, 1:nrow(x) is c(1, 0). seq_len(nrow(x)) returns
integer(0). For x with rows both give the same result.

``` r

# Triggers the rule
for (i in 1:nrow(df)) print(df[i, ])

# Better
for (i in seq_len(nrow(df))) print(df[i, ])
```

See: ?seq_len

### BASE003: Use seq_len(ncol(x)) instead of 1:ncol(x)

*error-prone, auto-fix*

When x has zero columns, 1:ncol(x) is c(1, 0). seq_len(ncol(x)) returns
integer(0).

``` r

# Triggers the rule
for (j in 1:ncol(m)) print(m[, j])

# Better
for (j in seq_len(ncol(m))) print(m[, j])
```

See: ?seq_len

### BASE004: Use is.na(x) instead of x == NA

*error-prone*

Any comparison with NA returns NA, so x == NA is never TRUE and if (x ==
NA) fails with ‘missing value where TRUE/FALSE needed’. Use is.na(x), or
!is.na(x) in place of x != NA.

``` r

# Triggers the rule
if (x == NA) x <- 0

# Better
if (is.na(x)) x <- 0
```

See: ?is.na

### BASE005: Use is.null(x) instead of x == NULL

*error-prone*

x == NULL returns logical(0), and if (logical(0)) is an error. Use
is.null(x).

``` r

# Triggers the rule
if (x != NULL) f(x)

# Better
if (!is.null(x)) f(x)
```

See: ?is.null

### BASE006: Use inherits(x, “cls”) instead of class(x) == “cls”

*error-prone*

Many objects have more than one class (for example a tibble has
c(“tbl_df”, “tbl”, “data.frame”)). class(x) == “cls” then returns
several values, and since R 4.2.0 using it in if() is an error.
inherits(x, “cls”) always returns a single TRUE or FALSE.

``` r

# Triggers the rule
if (class(fit) == "lm") summary(fit)

# Better
if (inherits(fit, "lm")) summary(fit)
```

See: ?inherits

### BASE007: Write TRUE and FALSE in full instead of T and F

*style*

T and F are ordinary variables that can be reassigned (T \<- 0 is
legal). TRUE and FALSE are reserved words.

``` r

# Triggers the rule
mean(x, na.rm = T)

# Better
mean(x, na.rm = TRUE)
```

See: ?TRUE

### BASE008: Use the logical value directly instead of comparing with TRUE or FALSE

*style*

if (x == TRUE) can be written if (x), and if (x == FALSE) as if (!x).
Use isTRUE(x) or isFALSE(x) if x may be NA or have length other than
one.

``` r

# Triggers the rule
if (done == TRUE) stop()

# Better
if (isTRUE(done)) stop()
```

See: ?isTRUE

### BASE009: Use seq_along(x) or seq_len(n) instead of seq(1, length(x))

*error-prone*

seq(1, length(x)) has the same problem as 1:length(x): when x is empty
it returns c(1, 0) instead of an empty vector. Use seq_along(x), or
seq_len(nrow(x)) for rows.

``` r

# Triggers the rule
for (i in seq(1, length(x))) y[i] <- x[i]

# Better
for (i in seq_along(x)) y[i] <- x[i]
```

See: ?seq_along

### BASE010: rm(list = ls()) does not give you a clean R session

*style*

It deletes your variables but keeps loaded packages, options and the
working directory, so the script can still depend on state left over
from earlier work. Restart R instead (in RStudio: Session \> Restart R).

``` r

# Triggers the rule
rm(list = ls())

# Better
x <- 1
```

See: <https://www.tidyverse.org/blog/2017/12/workflow-vs-script/>

### BASE011: setwd() ties the script to one folder on one computer

*style*

A script that calls setwd() with a fixed path fails on any other
computer and when the project folder moves. Open the project as an
RStudio project, or build paths with here::here(), and use paths
relative to the project folder.

``` r

# Triggers the rule
setwd("C:/Users/me/project")

# Better
d <- readRDS(file.path("data", "d.rds"))
```

See: <https://www.tidyverse.org/blog/2017/12/workflow-vs-script/>

## Memory allocation

### ALLOC001: Vector grown with c() inside a loop

*warning, inside loops only*

x \<- c(x, value) copies the whole vector on every iteration, so the
loop takes quadratic time. Pre-allocate with x \<- vector(“numeric”, n)
and assign x\[i\] \<- value, or replace the loop with a vectorised
expression.

``` r

# Triggers the rule
for (i in 1:3) out <- c(out, i)

# Better
out <- vector("numeric", 3); for (i in 1:3) out[i] <- i
```

See: Wickham (2019) Advanced R, 2nd ed., section 24.6

### ALLOC002: Rows added with rbind() inside a loop

*warning, inside loops only*

Each rbind() call copies all existing rows. Store each piece in a
pre-allocated list (pieces \<- vector(“list”, n)) and combine once after
the loop with do.call(rbind, pieces), data.table::rbindlist(pieces) or
dplyr::bind_rows(pieces).

``` r

# Triggers the rule
for (f in files) df <- rbind(df, read(f))

# Better
df <- do.call(rbind, lapply(files, read))
```

See: Wickham (2019) Advanced R, 2nd ed., section 24.6

### ALLOC003: Columns added with cbind() inside a loop

*warning, inside loops only*

Each cbind() call copies all existing columns. Pre-allocate a matrix of
the final size and assign m\[, j\] \<- value, or collect the columns in
a list and combine once after the loop.

``` r

# Triggers the rule
while (k < 3) m <- cbind(m, k)

# Better
m <- matrix(0, nrow = 2, ncol = 3)
```

See: Wickham (2019) Advanced R, 2nd ed., section 24.6

### ALLOC004: Vector or list grown with append() inside a loop

*warning, inside loops only*

append() copies the whole object on every call. Pre-allocate with
vector(“list”, n) or vector(“numeric”, n) and assign by index.

``` r

# Triggers the rule
for (i in 1:3) l <- append(l, i)

# Better
l <- vector("list", 3); for (i in 1:3) l[[i]] <- i
```

See: Wickham (2019) Advanced R, 2nd ed., section 24.6

### ALLOC005: String built up with paste() inside a loop

*warning, inside loops only*

Repeatedly appending to a string copies it on every iteration. Build a
character vector of the pieces and join once with paste(pieces, collapse
= ““).

``` r

# Triggers the rule
for (w in words) s <- paste0(s, w)

# Better
s <- paste(words, collapse = "")
```

See: ?paste

## Loops and the apply family

### LOOP001: for loop: check whether it can be vectorised or written with vapply()/lapply()

*suggestion*

Many element-wise loops can be replaced by a single vectorised call (for
example out \<- x \* 2). Where that is not possible, vapply() or
purrr::map_dbl() and friends state the result type and avoid manual
pre-allocation. A for loop over a pre-allocated result is not slow in
itself; the gain comes from vectorisation.

``` r

# Triggers the rule
for (i in seq_along(x)) y[i] <- x[i] * 2

# Better
y <- x * 2
```

See: Wickham (2019) Advanced R, 2nd ed., chapter 9

### LOOP002: Use vapply() instead of sapply() when the result type is known

*suggestion*

sapply() returns a vector, matrix or list depending on its input, and
list() when the input is empty. vapply(x, f, numeric(1)) always returns
the declared type and fails with a clear error when f returns something
else.

``` r

# Triggers the rule
means <- sapply(groups, mean)

# Better
means <- vapply(groups, mean, numeric(1))
```

See: ?vapply

### LOOP003: Use vapply() instead of unlist(lapply())

*suggestion*

unlist(lapply(x, f)) builds a list and then flattens it. vapply(x, f,
numeric(1)) (or purrr::map_dbl(x, f)) returns the vector directly and
checks the type of each result.

``` r

# Triggers the rule
means <- unlist(lapply(groups, mean))

# Better
means <- vapply(groups, mean, numeric(1))
```

See: ?vapply

### LOOP004: Use lengths(x) instead of sapply(x, length)

*suggestion*

lengths() is implemented in C and always returns an integer vector. Note
that sapply() on a character vector names the result by its values and
lengths() does not.

``` r

# Triggers the rule
n <- sapply(groups, length)

# Better
n <- lengths(groups)
```

See: ?lengths

### LOOP005: Consider purrr::pmap() or Map() instead of mapply()

*suggestion*

mapply() simplifies its result in the same unpredictable way as
sapply(). Map() always returns a list; purrr::pmap_dbl() and friends
return a vector of a declared type.

``` r

# Triggers the rule
z <- mapply(f, a, b)

# Better
z <- Map(f, a, b)
```

See: ?mapply

### LOOP006: Use rowSums(x) instead of apply(x, 1, sum)

*warning, auto-fix*

rowSums() is implemented in C. Measured about 3x faster on a 1000 x 1000
matrix, with identical results.

``` r

# Triggers the rule
totals <- apply(m, 1, sum)

# Better
totals <- rowSums(m)
```

See: ?rowSums

### LOOP007: Use colSums(x) instead of apply(x, 2, sum)

*warning, auto-fix*

colSums() is implemented in C and avoids extracting each column as a
separate vector.

``` r

# Triggers the rule
totals <- apply(m, 2, sum)

# Better
totals <- colSums(m)
```

See: ?colSums

### LOOP008: Use rowMeans(x) instead of apply(x, 1, mean)

*warning, auto-fix*

rowMeans() is implemented in C.

``` r

# Triggers the rule
avg <- apply(m, 1, mean)

# Better
avg <- rowMeans(m)
```

See: ?rowMeans

### LOOP009: Use colMeans(x) instead of apply(x, 2, mean)

*warning, auto-fix*

colMeans() is implemented in C. Measured about 12x faster on a 1000 x
1000 matrix, with identical results.

``` r

# Triggers the rule
avg <- apply(m, 2, mean)

# Better
avg <- colMeans(m)
```

See: ?colMeans

### LOOP010: Use do.call(rbind, x) instead of Reduce(rbind, x)

*warning*

Reduce() calls rbind() once per element and copies the growing result
each time. do.call(rbind, x) binds everything in one call: measured
about 7x faster for 500 small data frames. For lists of data frames,
data.table::rbindlist() and dplyr::bind_rows() are faster still. Not
rewritten automatically because the row names of the result can differ.

``` r

# Triggers the rule
all <- Reduce(rbind, pieces)

# Better
all <- do.call(rbind, pieces)
```

See: ?do.call

### LOOP011: ifelse(cond, TRUE, FALSE) is the same as cond

*style*

When cond is a logical vector, ifelse(cond, TRUE, FALSE) returns the
same values, including NA. Use cond directly, or as.logical(cond) if it
is not already logical.

``` r

# Triggers the rule
big <- ifelse(x > mean(x), TRUE, FALSE)

# Better
big <- x > mean(x)
```

See: ?ifelse

## dplyr

### DPLYR001: dplyr::do() is superseded

*warning*

Use reframe() for results with any number of rows per group,
group_modify() for data-frame-in, data-frame-out functions, or
tidyr::nest() with purrr::map().

``` r

# Triggers the rule
df %>% group_by(g) %>% do(fit = lm(y ~ x, .))

# Better
df %>% group_by(g) %>% group_modify(~ broom::tidy(lm(y ~ x, .x)))
```

See: ?dplyr::do

### DPLYR002: group_by() is never followed by ungroup() or .groups

*style*

A grouped data frame stays grouped after mutate() and filter(), which
changes the result of later steps. End the grouped section with
ungroup(), use summarise(…, .groups = “drop”), or use the .by argument
(dplyr \>= 1.1.0) for a single grouped operation.

``` r

# Triggers the rule
df %>% group_by(g) %>% mutate(z = x - mean(x))

# Better
df %>% mutate(z = x - mean(x), .by = g)
```

See: ?dplyr::group_by

### DPLYR003: rowwise() runs once per row; prefer a vectorised alternative

*suggestion*

rowwise() evaluates each expression separately for every row. For row
sums, means, minima and maxima use rowSums(), rowMeans(), pmin() or
pmax() inside an ordinary mutate().

``` r

# Triggers the rule
df %>% rowwise() %>% mutate(total = sum(c(a, b)))

# Better
df %>% mutate(total = a + b)
```

See: vignette(“rowwise”, package = “dplyr”)

### DPLYR004: Join without an explicit by argument

*style*

Without by, dplyr joins on every column with a shared name and prints a
message. The join silently changes if a column is added or renamed
later. State the key, for example by = “id” or by = join_by(id).

``` r

# Triggers the rule
left_join(orders, customers)

# Better
left_join(orders, customers, by = "customer_id")
```

See: ?dplyr::join_by

### DPLYR005: Scoped verbs (\_at, \_if, \_all) are superseded by across()

*style*

Replace for example mutate_at(vars(a, b), f) with mutate(across(c(a, b),
f)), and mutate_if(is.numeric, f) with mutate(across(where(is.numeric),
f)).

``` r

# Triggers the rule
mutate_if(df, is.numeric, round)

# Better
mutate(df, across(where(is.numeric), round))
```

See: vignette(“colwise”, package = “dplyr”)

### DPLYR006: vars() is superseded; use tidy-select inside across()

*style*

vars() only exists for the superseded scoped verbs.

``` r

# Triggers the rule
summarise_at(df, vars(a, b), mean)

# Better
summarise(df, across(c(a, b), mean))
```

See: vignette(“colwise”, package = “dplyr”)

### DPLYR007: Combine consecutive filter() calls into one

*suggestion*

filter(a) followed by filter(b) checks the rows twice. filter(a, b)
keeps the same rows in a single step.

``` r

# Triggers the rule
df %>% filter(year == 2024) %>% filter(sales > 0)

# Better
df %>% filter(year == 2024, sales > 0)
```

See: ?dplyr::filter

## data.table

### DT001: data.table::fread() reads large CSV files much faster than read.csv()

*suggestion*

fread() is multi-threaded and detects the separator and column types
automatically. It returns a data.table; pass data.table = FALSE to get a
data.frame. Defaults differ from read.csv() (for example in how it
handles quoted fields and strings that look like numbers), so check the
result.

``` r

# Triggers the rule
d <- read.csv("big.csv")

# Better
d <- data.table::fread("big.csv")
```

See: ?data.table::fread

### DT002: data.table::fwrite() writes large CSV files much faster than write.csv()

*suggestion*

fwrite() is multi-threaded. Unlike write.csv() it does not write row
names by default, so the files are not byte-for-byte identical.

``` r

# Triggers the rule
write.csv(d, "big.csv")

# Better
data.table::fwrite(d, "big.csv")
```

See: ?data.table::fwrite

### DT003: For large tables, consider data.table or dplyr joins instead of merge()

*suggestion*

Keyed data.table joins (X\[Y, on = “id”\]) and dplyr joins are usually
faster than base merge() on large data. merge() also sorts the result by
the key unless sort = FALSE.

``` r

# Triggers the rule
both <- merge(a, b, by = "id")

# Better
both <- a[b, on = "id"]
```

See: vignette(“datatable-joins”, package = “data.table”)

### DT004: x\[order(…), \] copies the data; data.table::setorder() sorts in place

*suggestion*

Reordering with x\[order(x\$a), \] allocates a full copy. On a
data.table, setorder(x, a) reorders by reference without a copy.

``` r

# Triggers the rule
df <- df[order(df$date), ]

# Better
data.table::setorder(dt, date)
```

See: ?data.table::setorder

### DT005: Use fread(…, data.table = FALSE) instead of as.data.frame(fread(…))

*suggestion*

fread() can return a data.frame directly, which avoids building a
data.table and then converting it.

``` r

# Triggers the rule
d <- as.data.frame(fread("big.csv"))

# Better
d <- fread("big.csv", data.table = FALSE)
```

See: ?data.table::fread

## Reading and writing files

### IO001: If this file is read repeatedly, store it in a binary format

*suggestion*

Parsing text is the slow part of reading a CSV. Convert the file once
with arrow::write_feather() or arrow::write_parquet() and read it with
arrow::read_feather() or arrow::read_parquet(). Parquet is also readable
from Python, Spark and DuckDB.

``` r

# Triggers the rule
d <- readr::read_csv("big.csv")

# Better
d <- arrow::read_parquet("big.parquet")
```

See: <https://arrow.apache.org/docs/r/>

### IO002: For intermediate files, write Feather or Parquet instead of CSV

*suggestion*

Feather and Parquet preserve column types, are smaller than CSV and are
read back much faster. Keep CSV for files meant for people or for tools
that only read text.

``` r

# Triggers the rule
write.table(d, "out.txt")

# Better
arrow::write_parquet(d, "out.parquet")
```

See: <https://arrow.apache.org/docs/r/>

### IO003: qs2::qs_save()/qs_read() are faster than saveRDS()/readRDS() for large objects

*suggestion*

qs2 serialises R objects with multi-threaded compression. Files written
by qs2 can only be read by qs2.

``` r

# Triggers the rule
saveRDS(fit, "fit.rds")

# Better
qs2::qs_save(fit, "fit.qs2")
```

See: <https://cran.r-project.org/package=qs2>

### IO004: File read inside a loop

*warning, inside loops only*

Reading a file is slow compared with working on data in memory. If the
loop reads the same file on every iteration, read it once before the
loop. If it reads a different file each time, read them with lapply()
into a list and combine once afterwards.

``` r

# Triggers the rule
for (s in sheets) d <- readxl::read_excel(path, s)

# Better
d <- lapply(sheets, readxl::read_excel, path = path)
```

See: Gillespie & Lovelace (2016) Efficient R Programming, chapter 5

### IO005: For large newline-delimited JSON, use jsonlite::stream_in()

*suggestion*

fromJSON() parses the whole document in memory. If the file has one JSON
record per line (NDJSON), jsonlite::stream_in() reads it in chunks with
bounded memory.

``` r

# Triggers the rule
d <- jsonlite::fromJSON("events.json")

# Better
d <- jsonlite::stream_in(file("events.ndjson"))
```

See: ?jsonlite::stream_in

### IO006: Prefer saveRDS()/readRDS() to save()/load()

*style*

load() creates objects under their saved names and can silently
overwrite variables. readRDS() returns one object that you assign to a
name of your choice.

``` r

# Triggers the rule
load("model.RData")

# Better
fit <- readRDS("model.rds")
```

See: ?readRDS

## Strings

### STR001: Add fixed = TRUE when the pattern is a plain string

*warning, auto-fix*

The pattern contains no regular-expression metacharacters, so fixed =
TRUE gives the same result without compiling a regular expression.
Measured about 2.5x to 3.5x faster for gsub() and grepl() on 1e5
strings.

``` r

# Triggers the rule
clean <- gsub("-", " ", x)

# Better
clean <- gsub("-", " ", x, fixed = TRUE)
```

See: ?regex

### STR002: Add fixed = TRUE to strsplit() when the separator is a plain string

*warning, auto-fix*

The separator contains no regular-expression metacharacters, so fixed =
TRUE gives the same result. Measured about 2x faster on 1e5 strings.

``` r

# Triggers the rule
parts <- strsplit(x, "_")

# Better
parts <- strsplit(x, "_", fixed = TRUE)
```

See: ?strsplit

### STR003: Use paste0() instead of paste(…, sep = ““)

*style, auto-fix*

paste0() is equivalent and shorter. The speed is the same.

``` r

# Triggers the rule
id <- paste("ID", n, sep = "")

# Better
id <- paste0("ID", n)
```

See: ?paste0

### STR004: Use nzchar(x) to test for empty strings

*warning*

!nzchar(x) and nzchar(x) test for empty strings without counting
characters: measured about 3x faster on 1e6 strings. They differ for NA:
nzchar(NA) is TRUE, while nchar(NA) == 0 is NA. Not rewritten
automatically for that reason.

``` r

# Triggers the rule
empty <- nchar(x) == 0

# Better
empty <- !nzchar(x)
```

See: ?nzchar

## Arithmetic

### MATH001: Use abs(x) instead of sqrt(x^2)

*warning, auto-fix*

abs(x) gives the same result for real numbers without squaring and
taking a root. Measured about 4x faster on 1e6 numbers.

``` r

# Triggers the rule
d <- sqrt(v^2)

# Better
d <- abs(v)
```

See: ?abs

### MATH002: Use match(value, x) instead of which(x == value)\[1\]

*warning, auto-fix*

which(x == value) compares every element and then collects all matching
positions. match() returns the first position (or NA) directly. Measured
2x to 4.5x faster on 1e6 integers.

``` r

# Triggers the rule
i <- which(ids == target)[1]

# Better
i <- match(target, ids)
```

See: ?match

### MATH003: Consider value %in% x instead of any(x == value)

*suggestion*

%in% is clearer and avoids allocating a logical vector. The two differ
when x contains NA and value is absent: any(x == value) returns NA,
value %in% x returns FALSE. Not rewritten automatically for that reason.

``` r

# Triggers the rule
found <- any(ids == 3)

# Better
found <- 3 %in% ids
```

See: ?`%in%`

### MATH004: Use sum(cond, na.rm = TRUE) instead of length(which(cond))

*warning, auto-fix*

Both count the TRUE values of a logical vector, ignoring NA. sum() does
not build the vector of positions. Measured about 8x faster on 1e6
values.

``` r

# Triggers the rule
n <- length(which(x > 0))

# Better
n <- sum(x > 0, na.rm = TRUE)
```

See: ?sum

### MATH005: Running total in a for loop: use sum() or cumsum()

*suggestion, inside loops only*

total \<- total + x\[i\] inside a loop can usually be written as sum(x),
and a vector of running totals as cumsum(x). Both are implemented in C.

``` r

# Triggers the rule
for (v in x) total <- total + v

# Better
total <- sum(x)
```

See: ?cumsum

### MATH006: Running product in a for loop: use prod() or cumprod()

*suggestion, inside loops only*

Use prod(x) for the product and cumprod(x) for running products.

``` r

# Triggers the rule
for (v in x) p <- p * v

# Better
p <- prod(x)
```

See: ?cumprod

### MATH007: Use sort(x, decreasing = TRUE) instead of rev(sort(x))

*style*

sort(x, decreasing = TRUE) says what it does in one call. The speed is
about the same. The two can order tied elements differently when x has
names.

``` r

# Triggers the rule
top <- rev(sort(x))

# Better
top <- sort(x, decreasing = TRUE)
```

See: ?sort

## Parallel processing

### PAR001: If each lapply() call is slow and independent, it can run in parallel

*suggestion*

future.apply::future_lapply() runs on all platforms.
parallel::mclapply() uses forking and runs in parallel only on macOS and
Linux. Parallelism helps when each call takes long (model fits, file or
network I/O); for fast calls the overhead outweighs the gain.

``` r

# Triggers the rule
fits <- lapply(files, fit_model)

# Better
fits <- future.apply::future_lapply(files, fit_model)
```

See: vignette(“parallel”, package = “parallel”)

### PAR002: If loop iterations are slow and independent, they can run in parallel

*suggestion*

Iterations that do not depend on each other can be run with
foreach::foreach() and %dopar% (with a backend such as doParallel), or
rewritten as future.apply::future_lapply().

``` r

# Triggers the rule
for (f in files) fit_model(f)

# Better
future.apply::future_lapply(files, fit_model)
```

See: <https://cran.r-project.org/package=foreach>

### PAR003: If each map() call is slow and independent, furrr::future_map() runs it in parallel

*suggestion*

furrr provides parallel versions of the purrr map functions. Call
future::plan(future::multisession) first.

``` r

# Triggers the rule
fits <- purrr::map(files, fit_model)

# Better
fits <- furrr::future_map(files, fit_model)
```

See: <https://cran.r-project.org/package=furrr>
