# RStudio add-ins

nitRo adds two commands to the RStudio **Addins** menu. Both work on the
code selected in the editor, or on the whole file if nothing is
selected.

## Usage

``` r
nitro_addin()

nitro_addin_fix()
```

## Value

The `"nitro"` object for the analysed code, invisibly.

## Details

- **Analyse code with nitRo** (`nitro_addin()`) prints a report in the
  console. Your code is not changed or run.

- **Apply nitRo fixes** (`nitro_addin_fix()`) replaces the code with the
  optimised version and prints the report. Only rules with an automatic
  fix change the code; comments and layout are kept. Use RStudio's
  **Undo** to revert.

You can bind either command to a keyboard shortcut in RStudio under
**Tools \> Modify Keyboard Shortcuts**. Both need the `rstudioapi`
package and must be run from RStudio.

## See also

[`nitro_text()`](https://vishalsharma3003.github.io/nitRo/reference/nitro_text.md),
which does the analysis.

## Examples

``` r
if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) &&
    rstudioapi::isAvailable()) {
  nitro_addin()
}
```
