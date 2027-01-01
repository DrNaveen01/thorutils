library(thorutils)
d <- tempfile()
dir.create(d)
setwd(d)
writeLines("invalid","bad.docx")
stopifnot(inherits(try(validate_docx("bad.docx"),silent=TRUE),"try-error"))
if(requireNamespace("officer",quietly=TRUE) && requireNamespace("yaml",quietly=TRUE)) {
  doc <- officer::read_docx()
  doc <- officer::body_add_par(doc,"BMI and WHO")
  doc <- officer::body_add_table(doc,data.frame(a=1:3,b=4:6))
  print(doc,target="a.docx")
  save_style(thor_style(),"style.yml")
  x <- thesis_format("a.docx","b.docx","style.yml")
  print(thesis_audit(x)$summary)
  stopifnot("BMI" %in% thesis_abbreviations(x))
  x <- table_width(x,c(2,2))
  x <- table_caption(x,"Results")
  x <- table_landscape(x)
  x <- docx_header(x,"Test")
  x <- thesis_pagination(x)
  x <- thesis_frontmatter(x,"front.docx")
  x <- thesis_masterchart(x,data.frame(ID=1:12,value=2:13),"chart.docx")
  stopifnot(thesis_audit(x)$tables==2)
  officer::read_docx(x) |> invisible()
  y <- prepare_thesis(input="a.docx",render=FALSE,check_citations=FALSE)
  stopifnot(file.exists(y$docx))
  quarto_thesis("project")
  stopifnot(!length(quarto_check("project")$unresolved))
  stopifnot(file.exists("project/index.qmd"))
}
if(requireNamespace("bibtex",quietly=TRUE)) {
  writeLines("@misc{key,title={Research},year={2020}}","ref.bib")
  writeLines("See [@key; @other] and @fig-test","index.qmd")
  stopifnot(identical(citation_check()$missing,"other"))
  bib_subset("ref.bib","key","subset.bib")
  bib_clean("ref.bib","clean.bib")
}
if(requireNamespace("qpdf",quietly=TRUE)) {
  grDevices::pdf("in.pdf")
  for(i in 1:3) {
    graphics::plot.new()
    graphics::text(.5,.5,paste("Sheet",i))
  }
  grDevices::dev.off()
  pdf_extract("in.pdf",3,"one.pdf")
  pdf_replace("in.pdf","one.pdf",1,"out.pdf")
  stopifnot(qpdf::pdf_length("out.pdf")==3)
  if(requireNamespace("pdftools",quietly=TRUE)) {
    stopifnot(grepl("Sheet 3",pdftools::pdf_text("out.pdf")[1]))
    if(requireNamespace("magick",quietly=TRUE)) pdf_crop("one.pdf","crop.pdf",1,dpi=72)
  }
}
if(requireNamespace("magick",quietly=TRUE) && requireNamespace("ggplot2",quietly=TRUE)) {
  figure_export(ggplot2::ggplot() + ggplot2::theme_void(),"panel",width=2,height=2,dpi=72,formats="png")
  figure_resize("panel.png","small.png",100)
  figure_combine(c("panel.png","small.png"),"both.png",geometry="100x100+2+2")
  stopifnot(figure_audit("both.png",1,min_dpi=100)$pass)
}
