\name{thor_style}
\alias{thor_style}
\title{THOR utilities}
\description{
Configure document style settings. Margins use inches in top, right, bottom, left order. Font sizes use points.
}
\usage{
thor_style(paper = "A4", font = "Times New Roman", font_size = 12, 
    line_spacing = 1.5, alignment = "justify", margins = c(1, 
        1, 1, 1.5), page_border = TRUE, border_color = "556B2F", 
    table_font_size = 11, table_spacing = 1, repeat_header = TRUE)
}
\arguments{
\item{paper}{Paper setting, as shown in the usage.}
\item{font}{Font family.}
\item{font_size}{Font Size setting, as shown in the usage.}
\item{line_spacing}{Line Spacing setting, as shown in the usage.}
\item{alignment}{Alignment setting, as shown in the usage.}
\item{margins}{Top, right, bottom and left or a scalar.}
\item{page_border}{Page Border setting, as shown in the usage.}
\item{border_color}{Border Color setting, as shown in the usage.}
\item{table_font_size}{Table Font Size setting, as shown in the usage.}
\item{table_spacing}{Table Spacing setting, as shown in the usage.}
\item{repeat_header}{Repeat Header setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
