\name{pdf_to_png}
\alias{pdf_to_png}
\alias{signature_pages}
\title{Export selected PDF pages as PNG images}
\usage{
pdf_to_png(file, pages, names, dpi = 300, output_dir = "images",
           crop = "auto", pad_mm = 3, threshold = 215, edge_mm = 1.5)

signature_pages(file = "assets/signatutres.pdf", pages = 1:6,
                names = c("hod", "guide", "co1", "co2", "co3", "candidate"),
                dpi = 600, output_dir = "images")
}
\arguments{
  \item{file}{Path to the source PDF.}
  \item{pages}{One-based page numbers to export.}
  \item{names}{One output filename per page, with or without the PNG extension.}
  \item{dpi}{Rasterisation resolution in dots per inch.}
  \item{output_dir}{Destination directory for the images.}
  \item{crop}{One of \code{"auto"}, \code{"none"}, or a numeric vector of
    four trim margins in millimetres ordered left, top, right and bottom.}
  \item{pad_mm}{Padding retained around detected content for automatic cropping.}
  \item{threshold}{Grayscale ink threshold on the 0 to 255 scale.}
  \item{edge_mm}{Outer strip ignored when detecting page content.}
}
\description{
Rasterise pages with optional crop settings. \code{signature_pages()} trims
one inch from each side at the requested rasterisation resolution.
}
\details{
Both functions require the optional \pkg{pdftools} and \pkg{magick}
packages. \code{crop = "none"} retains the whole page for title or cover
page images. If automatic cropping finds no content, the function keeps
the full page. Image colour is preserved.
}
\value{The generated PNG paths, returned invisibly.}
