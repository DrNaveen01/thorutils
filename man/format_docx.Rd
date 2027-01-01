\name{format_docx}
\alias{format_docx}
\alias{autofit_docx}
\alias{format_quarto}
\title{Format Word documents and Quarto outputs}
\description{Update page properties and top-level body tables in standard Word DOCX files.}
\usage{
format_docx(path, output = NULL, autofit = c("window", "content",
  "fixed", "keep"), page_border = TRUE, border_color = "556B2F",
  border_width = 2, border_distance = 31, border_from = c("page", "text"),
  a4 = FALSE, margins = NULL, overwrite = FALSE, style = NULL)

autofit_docx(path, output = NULL, autofit = "window", overwrite = FALSE)

format_quarto(...)
}
\arguments{
\item{path}{Path to one unencrypted DOCX.}
\item{output}{Destination. Defaults to a sibling file ending in -formatted.docx.}
\item{autofit}{Preferred full width, content width, fixed layout or unchanged. Window and content clear explicit cell widths.}
\item{page_border}{Replace borders in each section with a single line on every page. FALSE preserves existing borders.}
\item{border_color}{Six hexadecimal RGB digits with optional hash.}
\item{border_width}{Points, 0.25 to 12, rounded to eighths.}
\item{border_distance}{Whole points from 0 to 31.}
\item{border_from}{Measure from the page edge or text.}
\item{a4}{Set A4 size, respecting explicit landscape orientation.}
\item{margins}{Inches, one value or top, right, bottom, left. NULL preserves margins.}
\item{overwrite}{Allow replacement of an existing destination.}
\item{style}{Optional thor_style list or YAML path overriding page and text settings.}
\item{...}{Formatting arguments passed to format_docx. Exclude path, output and overwrite.}
}
\value{Invisibly returns the destination path or vector of rendered DOCX paths.}
\details{The Quarto hook replaces current DOCX outputs in place. The table-only wrapper preserves borders. Word determines final column widths.}
\examples{
\dontrun{
format_docx("chapter.docx", a4 = TRUE, margins = 1.1)
autofit_docx("results.docx")
}
}
