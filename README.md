# thorutils 0.1.0

Format ordinary DOCX files and Quarto output without launching Microsoft Word.

## Install locally

Run in the download directory with R 4.1 or later.

```r
install.packages(c("xml2", "zip"))
install.packages("thorutils_0.1.0.tar.gz", repos = NULL, type = "source")
library(thorutils)
```

## Ordinary Word document

```r
format_docx("thesis.docx", a4 = TRUE, margins = 1.1)
# Writes thesis-formatted.docx. Use overwrite = TRUE to replace an earlier copy.
autofit_docx("results.docx")
format_docx("chapter.docx", autofit = "keep", border_color = "556B2F",
            border_distance = 31, border_width = 2)
```

Default page size and margins are inherited. Supply margins in inches clockwise from the top.
The default single olive border replaces borders in every section. Use page_border = FALSE
to preserve borders. Fonts, paragraph styles, headers and footers are left alone.

## Quarto project

Copy the example once from the project root.

```r
file.copy(system.file("examples", "format_docx.R", package = "thorutils"),
          "format_docx.R")
```

Add the hook under the existing project key in _quarto.yml. Keep your current project type.

```yaml
project:
  type: book
  post-render:
    - format_docx.R
```

Render the project with quarto render. Close the output in Word first. The hook
rewrites only DOCX paths listed in QUARTO_PROJECT_OUTPUT_FILES.
Keep reference-doc for heading styles, fonts and page numbering.

## Scope and checks

Window requests 100% preferred width and content requests automatic width.
Both clear direct cell widths. Fixed retains existing grid widths and disables autofit.
Only top-level editable body tables are targeted, including tables produced by gt and
gtsummary. Images and nested tables are excluded. Word controls final layout.
Use ordinary unsigned, unencrypted DOCX with the standard w namespace.
Inspect a copy in Word for wrapping, merged cells and page breaks before submission.

## Project notes

Before publishing replace the example maintainer address in DESCRIPTION and confirm
the author and license. Run R CMD build thorutils and R CMD check --no-manual
on the resulting archive. Future work includes optional formatting of paragraph
styles, headings, captions and page numbering in plain Word documents and a
Windows native Word AutoFit backend.
