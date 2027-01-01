\name{bib_audit}
\alias{bib_audit}
\alias{bib_clean}
\alias{bib_convert}
\alias{bib_merge}
\alias{bib_subset}
\title{BIB utilities}
\description{
Inspect BibTeX with bibtex. Conversion requires Pandoc. Review metadata and duplicate candidates before submitting.
}
\usage{
bib_audit(bibliography = "ref.bib")
bib_clean(input, output)
bib_convert(input, output)
bib_merge(input, output)
bib_subset(input, keys, output)
}
\arguments{
\item{bibliography}{BibTeX file path.}
\item{input}{Input file or files.}
\item{output}{Destination path or directory. Use a fresh path.}
\item{keys}{Keys setting, as shown in the usage.}
}
\value{Editing functions return a path or native writer result. Inspection functions return data, counts or a report.}
