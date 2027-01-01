\name{prepare_thesis}
\alias{prepare_thesis}
\title{PREPARE utilities}
\description{
Render or use a DOCX, format it, insert selected lists and create a submission copy. PDF conversion requires soffice. Refresh fields in Word.
}
\usage{
prepare_thesis(project = ".", style = thor_style(), render = TRUE, 
    format_tables = TRUE, format_figures = TRUE, check_citations = TRUE, 
    list_of_tables = TRUE, list_of_figures = TRUE, masterchart = NULL, 
    masterchart_pages = 3, audit = TRUE, output = "submission", 
    input = NULL, pdf = FALSE)
}
\arguments{
\item{project}{Project directory.}
\item{style}{Style list or YAML path.}
\item{render}{Render setting, as shown in the usage.}
\item{format_tables}{Format Tables setting, as shown in the usage.}
\item{format_figures}{Format Figures setting, as shown in the usage.}
\item{check_citations}{Check Citations setting, as shown in the usage.}
\item{list_of_tables}{List of Tables setting, as shown in the usage.}
\item{list_of_figures}{List of Figures setting, as shown in the usage.}
\item{masterchart}{Masterchart setting, as shown in the usage.}
\item{masterchart_pages}{Masterchart Pages setting, as shown in the usage.}
\item{audit}{Audit setting, as shown in the usage.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{input}{Input file or files.}
\item{pdf}{Pdf setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
