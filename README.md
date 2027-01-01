# thorutils 0.3.0

Format ordinary DOCX files and Quarto output without launching Microsoft Word.

## Install locally

Run in the download directory with R 4.1 or later.

```r
install.packages(c("xml2", "zip"))
install.packages("thorutils_0.3.0.tar.gz", repos = NULL, type = "source")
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

## PDF pages and Quarto resources

Install the optional rendering dependencies to export PDF pages.

~~~r
install.packages(c("pdftools", "magick"))

pdf_to_png(
  file = "_book/thesis.pdf",
  pages = 1,
  names = "title_page.png",
  dpi = 450,
  crop = "none"
)

signature_pages("assets/signed_documents.pdf", pages = 1:2,
                names = c("hod", "guide"))
~~~

The signature helper trims one inch on each edge. The general exporter can
also detect content automatically or use four fixed millimetre margins.

~~~r
system.file("quarto", "signature_fit.tex", package = "thorutils")
system.file("quarto", "citations-after-period.lua", package = "thorutils")
~~~

Copy the needed resources into the Quarto project. Use the TeX file as an
included header to define the signature frame. Run the Lua filter before
citeproc to move eligible parenthetical citations after sentence periods.

## Scope and checks

Window requests 100% preferred width and content requests automatic width.
Both clear direct cell widths. Fixed retains existing grid widths and disables autofit.
Only top-level editable body tables are targeted, including tables produced by gt and
gtsummary. Images and nested tables are excluded. Word controls final layout.
Use ordinary unsigned, unencrypted DOCX with the standard w namespace.
Inspect a copy in Word for wrapping, merged cells and page breaks before submission.

## Install from GitHub

~~~r
install.packages("remotes")
remotes::install_github("DrNaveen01/thorutils", ref = "feature/thesis-tools",
                         dependencies = TRUE, upgrade = "never")
library(thorutils)
~~~

## Format and inspect a thesis

~~~r
validate_docx("test.docx")
s <- thor_style(margins = c(top = 1, right = 1, bottom = 1, left = 1.5))
save_style(s, "thesis.yml")
x <- format_docx("test.docx", output = "styled.docx", style = "thesis.yml")
y <- table_format(x, tables = 1, border = "three_line", size = 11)
thesis_audit(y, s)$summary
thesis_masterchart(y, data = "masterchart.xlsx", output = "with-chart.docx",
                   min_font_size = 7, max_pages = 3)
~~~

Styles set direct formatting on all body runs, including headings, and then apply
table overrides. Use individual helpers to limit the changes. Margins and column
widths are in inches. Document selection indices start at 1. Table helpers work
best with rectangular tables. A repeated header uses the first row only.
Default headers, footers and watermarks replace the corresponding default part.
A watermark replaces the default header. First and even page parts are separate.
Page numbering assumes the required section breaks already exist.

~~~r
docx_margins("test.docx", left = 1.5) |>
  docx_page_border(color = "556B2F") |>
  docx_save("bordered.docx")
thesis_pagination("two-sections.docx", main_section = 2, output = "numbered.docx")
~~~

Each editing step creates a file. Use new names to avoid overwriting earlier
work. Masterchart size is an estimate for A4 landscape and requires visual
verification. A failed fit leaves the source unchanged. Use de-identified data.
The audit inspects explicit properties only. Missing or inherited values,
page overflow, heading hierarchy and institutional requirements need human review.

## Quarto and citations

~~~r
quarto_thesis("MyThesis", degree = "MD", format = "docx")
quarto_check("MyThesis")
citation_check("MyThesis")$summary
quarto_bundle("MyThesis", "source.zip", files = c("_quarto.yml", "index.qmd", "ref.bib"))
~~~

The bundle includes only the listed files. Add all chapters and required assets
explicitly. Supply a local CSL file to citation_style. Citation scanning uses
regular expressions and can miss complex syntax. Inspect duplicate candidates
before merging. BibTeX round trips may change field formatting. Pandoc on PATH
is required for bib_convert(). Copy the filter with citation_after_period()
and register it in Quarto before citeproc. Review quarto_clean() output before
setting dry_run = FALSE, which deletes .quarto and _freeze.

~~~r
result <- prepare_thesis(input = "thesis.docx", render = FALSE, style = s,
                         masterchart = "masterchart.csv", output = "submission")
result$audit$summary
~~~

Rendering requires the quarto R package and Quarto CLI. Supply input if the
_book directory does not contain exactly one DOCX. Optional pdf = TRUE calls
LibreOffice via soffice. List fields are prepended and rely on Word SEQ
captions. Refresh fields in Word with Ctrl+A and F9 before final PDF export.
Check annexures in Word because imported DOCX parts use altChunk. Signature
images are appended on new pages. For replacing existing pages use pdf_replace().

## PDF and figures

~~~r
pdf_replace("thesis.pdf", "signed.pdf", pages = c(1, 3), output = "signed-thesis.pdf")
pdf_extract("signed-thesis.pdf", 1:3, "preview.pdf")
figure_audit("figure.png", width = 6.5, min_dpi = 300)
~~~

Use qpdf for page operations. Compression may not reduce file size. Replacing
pages reconstructs the PDF and may lose outlines, links or forms. Editing
invalidates digital signatures. pdf_bookmarks() needs pdftk and replaces
outlines with a flat list. pdf_crop() and pdf_trim() rasterise all pages,
losing searchable text and vector content. The first page sets the output
canvas. Use these only for scans. Figure resolution is effective pixels per
inch at the requested width. Install magick and pdftools for scans, ggplot2
for plot export, yaml for presets, officer for Word imports, readxl for Excel
and bibtex for reference checks.
