\name{figure_audit}
\alias{figure_audit}
\alias{figure_combine}
\alias{figure_dpi}
\alias{figure_export}
\alias{figure_label}
\alias{figure_resize}
\alias{figure_trim}
\title{FIGURE utilities}
\description{
Prepare figures with magick or export plots using ggplot2. Effective resolution is measured at the given print width.
}
\usage{
figure_audit(input, width, min_dpi = 300)
figure_combine(input, output, columns = 2, geometry = "800x800+5+5")
figure_dpi(input, width)
figure_export(plot, filename, width = 6.5, height = 4, dpi = 600, 
    formats = c("png", "tiff", "pdf"))
figure_label(input, output, label, size = 30, color = "black")
figure_resize(input, output, width)
figure_trim(input, output, fuzz = 0)
}
\arguments{
\item{input}{Input file or files.}
\item{width}{Inches for print size, pixels for resizing.}
\item{min_dpi}{Min Dpi setting, as shown in the usage.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{columns}{Columns setting, as shown in the usage.}
\item{geometry}{Geometry setting, as shown in the usage.}
\item{plot}{Plot setting, as shown in the usage.}
\item{filename}{Filename setting, as shown in the usage.}
\item{height}{Height setting, as shown in the usage.}
\item{dpi}{Resolution in dots per inch.}
\item{formats}{Formats setting, as shown in the usage.}
\item{label}{Label setting, as shown in the usage.}
\item{size}{Font size in points.}
\item{color}{Color setting, as shown in the usage.}
\item{fuzz}{Fuzz setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
