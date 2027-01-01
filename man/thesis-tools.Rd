\name{thesis_abbreviations}
\alias{thesis_abbreviations}
\alias{thesis_annexure}
\alias{thesis_audit}
\alias{thesis_format}
\alias{thesis_frontmatter}
\alias{thesis_lof}
\alias{thesis_lot}
\alias{thesis_masterchart}
\alias{thesis_pagination}
\alias{thesis_signature}
\alias{thesis_toc}
\title{THESIS utilities}
\description{
Prepare thesis documents. Index fields need refreshing in Word. Masterchart pagination is estimated. Audits check explicit formatting only.
}
\usage{
thesis_abbreviations(path)
thesis_annexure(path, files, output)
thesis_audit(path, preset = thor_style())
thesis_format(path, output = NULL, style = thor_style(), ...)
thesis_frontmatter(path, output)
thesis_lof(path, output = NULL)
thesis_lot(path, output = NULL)
thesis_masterchart(path, data, output, orientation = "landscape", paper = "A4", 
    max_pages = 3, repeat_header = TRUE, min_font_size = 7)
thesis_pagination(path, main_section = 2, output = NULL)
thesis_signature(path, images, output, width = 6, height = 9)
thesis_toc(path, output = NULL)
}
\arguments{
\item{path}{Document or style path.}
\item{files}{Files setting, as shown in the usage.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{preset}{Preset setting, as shown in the usage.}
\item{style}{Style list or YAML path.}
\item{...}{Additional arguments forwarded to the underlying function.}
\item{data}{Data frame, CSV or Excel path.}
\item{orientation}{Orientation setting, as shown in the usage.}
\item{paper}{Paper setting, as shown in the usage.}
\item{max_pages}{Max Pages setting, as shown in the usage.}
\item{repeat_header}{Repeat Header setting, as shown in the usage.}
\item{min_font_size}{Min Font Size setting, as shown in the usage.}
\item{main_section}{Main Section setting, as shown in the usage.}
\item{images}{Images setting, as shown in the usage.}
\item{width}{Inches for print size, pixels for resizing.}
\item{height}{Height setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
