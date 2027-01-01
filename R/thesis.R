thesis_masterchart <- function(path,data,output,orientation="landscape",paper="A4",
                               max_pages=3,repeat_header=TRUE,min_font_size=7) {
  stopifnot(orientation=="landscape",paper=="A4",max_pages>=1,min_font_size>=1,min_font_size<=12)
  if(is.character(data)) data <- if(grepl("[.]xlsx?$",data,ignore.case=TRUE))
    readxl::read_excel(data) else utils::read.csv(data,check.names=FALSE,colClasses="character")
  stopifnot(is.data.frame(data),nrow(data)>0,ncol(data)>0)
  cells <- rbind(names(data),as.matrix(data))
  cells[is.na(cells)] <- ""
  chars <- matrix(nchar(cells,type="width"),nrow(cells))
  weights <- pmax(apply(chars,2,max),4)^0.65
  widths <- floor(14800*weights/sum(weights))
  for(size in seq(12,min_font_size,by=-0.5)) {
    capacity <- floor((widths/20-5)/(size*0.6))
    if(any(capacity<1)) next
    heights <- apply(ceiling(sweep(chars,2,capacity,"/")),1,function(x) max(1,x)*size*1.35+3)
    pages <- 1L
    used <- heights[1]
    for(h in heights[-1]) {
      if(used+h>480) {
        pages <- pages+1L
        used <- if(repeat_header) heights[1] else 0
      }
      used <- used+h
      if(used>480) pages <- Inf
    }
    if(pages<=max_pages) break
  }
  if(any(capacity<1) || pages>max_pages) stop("Estimated page budget exceeded at minimum font size.")
  message("Estimated ",pages," page(s) at ",size," pt. Verify the rendered document.")
  modify_word(path,output,function(body,sections) {
    last <- xml_find_first(body,"./w:sectPr",word_ns)
    tab <- xml_add_sibling(last,"w:tbl",.where="before")
    section_break(tab,"before",last,FALSE)
    property(last,"pgSz",c("pgMar","pgBorders","cols"),c(w=16838,h=11906,orient="landscape"))
    property(last,"pgMar",c("pgBorders","cols"),c(left=900,right=900,top=900,bottom=900,header=450,footer=450,gutter=0))
    pr <- xml_add_child(tab,"w:tblPr")
    property(pr,"tblW",NULL,c(type="dxa",w=sum(widths)))
    property(pr,"tblLayout",NULL,c(type="fixed"))
    grid <- xml_add_child(tab,"w:tblGrid")
    for(w in widths) {
      col <- xml_add_child(grid,"w:gridCol")
      xml_set_attr(col,"w:w",as.character(w),ns=word_ns)
    }
    for(i in seq_len(nrow(cells))) {
      row <- xml_add_child(tab,"w:tr")
      for(j in seq_along(widths)) {
        cell <- xml_add_child(row,"w:tc")
        property(xml_add_child(cell,"w:tcPr"),"tcW",NULL,c(w=widths[j],type="dxa"))
        paragraph(cell,cells[i,j])
      }
    }
    table_edit(body,length(xml_find_all(body,".//w:tbl[not(ancestor::w:tbl)]",word_ns)),
               repeat_header,FALSE,"Arial",size,1,"center","grid")
  })
}
thesis_format <- function(path,output=NULL,style=thor_style(),...)
  format_docx(path,output,style=style,...)
thesis_audit <- function(path,preset=thor_style()) {
  s <- read_style(preset)
  x <- read_main(path)
  find <- function(query) xml_find_all(x,query,word_ns)
  val <- function(query,key) xml_attr(find(query),paste0("w:",key),ns=word_ns)
  checks <- list()
  add <- function(key,values,expected) {
    checks[[key]] <<- data.frame(check=key,expected=expected,observed=paste(unique(values),collapse=", "),
      status=if(!length(values) || anyNA(values)) "Review" else if(all(values==expected)) "Pass" else "Fail")
  }
  margins <- rep_len(s$margins,4)
  sides <- c("top","right","bottom","left")
  for(i in 1:4) add(sides[i],as.numeric(val("//w:sectPr/w:pgMar",sides[i]))/1440,margins[i])
  if(s$paper=="A4") add("A4 dimensions",paste(pmin(as.numeric(val("//w:sectPr/w:pgSz","w")),as.numeric(val("//w:sectPr/w:pgSz","h"))),
    pmax(as.numeric(val("//w:sectPr/w:pgSz","w")),as.numeric(val("//w:sectPr/w:pgSz","h")))),"11906 16838")
  add("Body font",val("//w:body/w:p/w:r/w:rPr/w:rFonts","ascii"),s$font)
  add("Body points",as.numeric(val("//w:body/w:p/w:r/w:rPr/w:sz","val"))/2,s$font_size)
  add("Body spacing",as.numeric(val("//w:body/w:p/w:pPr/w:spacing","line"))/240,s$line_spacing)
  add("Table points",as.numeric(val("//w:tbl//w:rPr/w:sz","val"))/2,s$table_font_size)
  summary <- do.call(rbind,checks)
  list(summary=summary,errors=summary[summary$status=="Fail",],warnings=summary[summary$status=="Review",],
       tables=length(find("//w:tbl")),figures=length(find("//w:drawing")),
       references=xml_text(find("//w:instrText")))
}

prepare_thesis <- function(project=".",style=thor_style(),render=TRUE,format_tables=TRUE,
                           format_figures=TRUE,check_citations=TRUE,list_of_tables=TRUE,
                           list_of_figures=TRUE,masterchart=NULL,masterchart_pages=3,
                           audit=TRUE,output="submission",input=NULL,pdf=FALSE) {
  if(render) quarto_render(project,"docx")
  if(is.null(input)) {
    candidates <- list.files(file.path(project,"_book"),"[.]docx$",full.names=TRUE)
    if(length(candidates)!=1) stop("Supply input pointing to one rendered DOCX.")
    input <- candidates
  }
  if(!dir.exists(output)) dir.create(output,recursive=TRUE)
  dest <- fresh(file.path(output,"submission.docx"))
  d <- tempfile()
  dir.create(d)
  on.exit(unlink(d,recursive=TRUE))
  temp <- function() tempfile(tmpdir=d,fileext=".docx")
  s <- read_style(style)
  x <- if(format_tables) thesis_format(input,temp(),s) else
    format_docx(input,temp(),"keep",s$page_border,s$border_color,a4=s$paper=="A4",margins=s$margins)
  if(format_figures) x <- docx_figure_fit(x,output=temp())
  if(list_of_figures) x <- thesis_lof(x,temp())
  if(list_of_tables) x <- thesis_lot(x,temp())
  if(!is.null(masterchart)) x <- thesis_masterchart(x,masterchart,temp(),max_pages=masterchart_pages)
  report <- if(audit) thesis_audit(x,style)
  citations <- if(check_citations && file.exists(file.path(project,"ref.bib"))) citation_check(project)
  docx_save(x,dest)
  result_pdf <- if(pdf) export_pdf(dest)
  list(docx=normalizePath(dest),pdf=result_pdf,audit=report,citations=citations,warnings=report$warnings,
       log="Refresh fields and verify pagination in Word before submission.")
}

export_pdf <- function(path) {
  tool <- Sys.which("soffice")
  if(!nzchar(tool)) stop("DOCX saved. Install LibreOffice with soffice on PATH for PDF export.")
  dest <- fresh(paste0(tools::file_path_sans_ext(path),".pdf"))
  status <- system2(tool,c("--headless","--convert-to","pdf","--outdir",
                           shQuote(normalizePath(dirname(path))),shQuote(normalizePath(path))))
  if(status!=0 || !file.exists(dest)) stop("DOCX saved. LibreOffice PDF conversion failed.")
  normalizePath(dest)
}
