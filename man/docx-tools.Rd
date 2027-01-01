\name{docx_figure_caption}
\alias{docx_figure_caption}
\alias{docx_figure_fit}
\alias{docx_font}
\alias{docx_footer}
\alias{docx_header}
\alias{docx_margins}
\alias{docx_orientation}
\alias{docx_page_border}
\alias{docx_page_number}
\alias{docx_remove_blank}
\alias{docx_save}
\alias{docx_spacing}
\alias{docx_watermark}
\title{DOCX utilities}
\description{
Modify the main Word document. Header and footer operations replace default parts. Orientation uses one-based section numbers.
}
\usage{
docx_figure_caption(path, captions, output = NULL)
docx_figure_fit(path, width = 6, output = NULL)
docx_font(path, font, size = NULL, output = NULL)
docx_footer(path, text, output = NULL, page = FALSE)
docx_header(path, text, output = NULL)
docx_margins(path, top = 1, right = 1, bottom = 1, left = 1, gutter = 0, 
    output = NULL)
docx_orientation(path, orientation = "landscape", sections = "all", 
    output = NULL)
docx_page_border(path, color = "556B2F", output = NULL, ...)
docx_page_number(path, sections = "all", format = "decimal", start = 1, 
    output = NULL, footer = TRUE)
docx_remove_blank(path, output = NULL)
docx_save(path, output)
docx_spacing(path, line, output = NULL)
docx_watermark(path, text = "DRAFT", output = NULL)
}
\arguments{
\item{path}{Document or style path.}
\item{captions}{Captions setting, as shown in the usage.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{width}{Inches for print size, pixels for resizing.}
\item{font}{Font family.}
\item{size}{Font size in points.}
\item{text}{Text setting, as shown in the usage.}
\item{page}{Page setting, as shown in the usage.}
\item{top}{Top setting, as shown in the usage.}
\item{right}{Right setting, as shown in the usage.}
\item{bottom}{Bottom setting, as shown in the usage.}
\item{left}{Left setting, as shown in the usage.}
\item{gutter}{Gutter setting, as shown in the usage.}
\item{orientation}{Orientation setting, as shown in the usage.}
\item{sections}{One-based section indices or all.}
\item{color}{Color setting, as shown in the usage.}
\item{...}{Additional arguments forwarded to the underlying function.}
\item{format}{Format setting, as shown in the usage.}
\item{start}{Start setting, as shown in the usage.}
\item{footer}{Footer setting, as shown in the usage.}
\item{line}{Line setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
