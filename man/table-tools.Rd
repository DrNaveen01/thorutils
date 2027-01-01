\name{table_alignment}
\alias{table_alignment}
\alias{table_autofit}
\alias{table_border}
\alias{table_caption}
\alias{table_font}
\alias{table_format}
\alias{table_landscape}
\alias{table_prevent_split}
\alias{table_repeat_header}
\alias{table_spacing}
\alias{table_width}
\title{TABLE utilities}
\description{
Format top-level Word tables by one-based index. Widths are in inches. Landscape inserts A4 section breaks.
}
\usage{
table_alignment(path, alignment = "center", tables = "all", output = NULL)
table_autofit(path, autofit = "window", tables = "all", output = NULL)
table_border(path, border = "three_line", tables = "all", output = NULL)
table_caption(path, captions, output = NULL)
table_font(path, font = "Times New Roman", size = 11, tables = "all", 
    output = NULL)
table_format(path, output = NULL, tables = "all", autofit = "window", 
    repeat_header = TRUE, allow_split = FALSE, font = NULL, size = NULL, 
    line_spacing = NULL, border = NULL, alignment = NULL, overwrite = FALSE)
table_landscape(path, tables = "all", output = NULL)
table_prevent_split(path, tables = "all", output = NULL)
table_repeat_header(path, tables = "all", output = NULL)
table_spacing(path, line = 1, tables = "all", output = NULL)
table_width(path, widths, tables = "all", output = NULL)
}
\arguments{
\item{path}{Document or style path.}
\item{alignment}{Alignment setting, as shown in the usage.}
\item{tables}{One-based table indices or all.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{autofit}{Autofit setting, as shown in the usage.}
\item{border}{Border setting, as shown in the usage.}
\item{captions}{Captions setting, as shown in the usage.}
\item{font}{Font family.}
\item{size}{Font size in points.}
\item{repeat_header}{Repeat Header setting, as shown in the usage.}
\item{allow_split}{Allow Split setting, as shown in the usage.}
\item{line_spacing}{Line Spacing setting, as shown in the usage.}
\item{overwrite}{Permit replacing the destination.}
\item{line}{Line setting, as shown in the usage.}
\item{widths}{Widths setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
