library(thorutils)
library(xml2)
d <- tempfile()
dir.create(file.path(d,"word"), recursive = TRUE)
ns <- "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
writeLines(paste0('<w:document xmlns:w="',ns,'"><w:body><w:p><w:pPr><w:sectPr/></w:pPr></w:p>',
  '<w:tbl><w:tblGrid/><w:tr><w:tc><w:p/></w:tc></w:tr></w:tbl>',
  '<w:sectPr><w:cols/></w:sectPr></w:body></w:document>'), file.path(d,"word/document.xml"))
f <- tempfile(fileext = ".docx")
zip::zipr(f,"word/document.xml",root=d,mode="mirror")
inspect <- function(x) {
  zip::unzip(x,exdir=d)
  read_xml(file.path(d,"word/document.xml"))
}
x <- autofit_docx(f)
stopifnot(!length(xml_find_all(inspect(x), "//w:pgBorders")))
stopifnot(inherits(try(format_docx(f),silent=TRUE),"try-error"))
Sys.setenv(QUARTO_PROJECT_OUTPUT_FILES=paste(x,"other.html",sep="\n"))
for (i in 1:2) format_quarto(a4=TRUE,margins=1.1)
doc <- inspect(x)
stopifnot(length(xml_find_all(doc,"//w:pgBorders"))==2,
          length(xml_find_all(doc,"//w:pgMar[@w:left='1584']"))==2,
          length(xml_find_all(doc,"//w:tblW[@w:w='5000']"))==1,
          !length(xml_find_all(inspect(f),"//w:pgBorders")))
