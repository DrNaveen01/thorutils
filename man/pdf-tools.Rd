\name{pdf_bookmarks}
\alias{pdf_bookmarks}
\alias{pdf_compress}
\alias{pdf_crop}
\alias{pdf_extract}
\alias{pdf_merge}
\alias{pdf_remove}
\alias{pdf_replace}
\alias{pdf_rotate}
\alias{pdf_trim}
\title{PDF utilities}
\description{
Manage PDF pages with qpdf. Crop and trim rasterise pages on a canvas sized from the first page. Bookmark replacement requires pdftk.
}
\usage{
pdf_bookmarks(input, pages, titles, output)
pdf_compress(input, output)
pdf_crop(input, output, margins, unit = "mm", dpi = 300)
pdf_extract(input, pages, output)
pdf_merge(input, output)
pdf_remove(input, pages, output)
pdf_replace(input, replacement, pages, output)
pdf_rotate(input, pages, output, angle = 90)
pdf_trim(input, output, dpi = 300, fuzz = 0)
}
\arguments{
\item{input}{Input file or files.}
\item{pages}{One-based page numbers.}
\item{titles}{Titles setting, as shown in the usage.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{margins}{Top, right, bottom and left or a scalar.}
\item{unit}{Unit setting, as shown in the usage.}
\item{dpi}{Resolution in dots per inch.}
\item{replacement}{Replacement setting, as shown in the usage.}
\item{angle}{Angle setting, as shown in the usage.}
\item{fuzz}{Fuzz setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
