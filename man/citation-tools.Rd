\name{citation_after_period}
\alias{citation_after_period}
\alias{citation_check}
\alias{citation_duplicates}
\alias{citation_extract}
\alias{citation_unused}
\title{CITATION utilities}
\description{
Scan common Pandoc citation syntax outside code fences. Review matches manually. The filter helper copies the Lua file for use before citeproc.
}
\usage{
citation_after_period(output = "citations-after-period.lua")
citation_check(project = ".", bibliography = file.path(project, "ref.bib"))
citation_duplicates(bibliography = "ref.bib")
citation_extract(project = ".")
citation_unused(project = ".", bibliography = file.path(project, "ref.bib"))
}
\arguments{
\item{output}{Destination path or directory. Use a fresh path.}
\item{project}{Project directory.}
\item{bibliography}{BibTeX file path.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
