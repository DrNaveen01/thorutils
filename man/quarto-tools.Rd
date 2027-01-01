\name{quarto_bundle}
\alias{quarto_bundle}
\alias{quarto_check}
\alias{quarto_chunks}
\alias{quarto_clean}
\alias{quarto_manuscript}
\alias{quarto_protocol}
\alias{quarto_reference}
\alias{quarto_render}
\alias{quarto_thesis}
\alias{quarto_yaml}
\title{QUARTO utilities}
\description{
Create and inspect Quarto projects. Use a new folder for scaffolds and an explicit file list for bundles. Cleaning defaults to a preview.
}
\usage{
quarto_bundle(project, output, files)
quarto_check(project = ".")
quarto_chunks(project = ".")
quarto_clean(project = ".", dry_run = TRUE)
quarto_manuscript(project, format = "docx", bibliography = "ref.bib")
quarto_protocol(project, format = "docx", bibliography = "ref.bib")
quarto_reference(output, style = thor_style())
quarto_render(project = ".", format = "docx", ...)
quarto_thesis(project, institution = "", degree = "", format = c("docx", 
    "pdf"), bibliography = "ref.bib", citation_style = NULL)
quarto_yaml(title, format = c("docx", "pdf"), chapters = NULL, 
    bibliography = NULL)
}
\arguments{
\item{project}{Project directory.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{files}{Files setting, as shown in the usage.}
\item{dry_run}{Preview paths without deletion.}
\item{format}{Format setting, as shown in the usage.}
\item{bibliography}{BibTeX file path.}
\item{style}{Style list or YAML path.}
\item{...}{Additional arguments forwarded to the underlying function.}
\item{institution}{Institution setting, as shown in the usage.}
\item{degree}{Degree setting, as shown in the usage.}
\item{citation_style}{Citation Style setting, as shown in the usage.}
\item{title}{Title setting, as shown in the usage.}
\item{chapters}{Chapters setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
