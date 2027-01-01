validate_docx <- function(path) {
  if (!is.character(path) || length(path)!=1 || is.na(path) ||
      !grepl("[.]docx$",path,ignore.case=TRUE))
    stop("Use a filename ending in .docx without trailing punctuation.",call.=FALSE)
  if (!file.exists(path) || dir.exists(path)) stop("DOCX file not found: ",path)
  if (!file.size(path)) stop("Empty DOCX. Save the document in Word before formatting.")
  files <- tryCatch(zip::zip_list(path)$filename,error=function(e)
    stop("Cannot read the DOCX archive. Save an unencrypted Word document (.docx). ",conditionMessage(e),call.=FALSE))
  if (!"word/document.xml" %in% files || anyDuplicated(files) ||
      any(grepl("^/|^[A-Za-z]:|(^|/)[.][.](/|$)",chartr("\\","/",files))))
    stop("Invalid DOCX structure or archive paths.")
  invisible(files)
}

select_nodes <- function(x,i) {
  if (identical(i,"all")) return(x)
  stopifnot(is.numeric(i),length(i)>0,all(i %in% seq_along(x)))
  x[unique(i)]
}

thor_style <- function(paper="A4",font="Times New Roman",font_size=12,
                       line_spacing=1.5,alignment="justify",margins=c(1,1,1,1.5),
                       page_border=TRUE,border_color="556B2F",table_font_size=11,
                       table_spacing=1,repeat_header=TRUE) {
  stopifnot(paper %in% c("A4","keep"), alignment %in% c("justify","left","center","right"),
            all(c(font_size,line_spacing,table_font_size,table_spacing)>0))
  if (!is.null(names(margins))) {
    stopifnot(setequal(names(margins),c("top","right","bottom","left")))
    margins <- unname(margins[c("top","right","bottom","left")])
  }
  as.list(environment())
}
save_style <- function(style,path) {
  stopifnot(!file.exists(path))
  yaml::write_yaml(do.call(thor_style,style),path)
  invisible(path)
}
read_style <- function(x) do.call(thor_style,if(is.character(x)) yaml::read_yaml(x,eval.expr=FALSE) else x)

text_properties <- function(node,font=NULL,size=NULL,line=NULL,alignment=NULL) {
  if (!is.null(font) || !is.null(size)) for(r in xml_find_all(node,".//w:r",word_ns)) {
    pr <- property(r,"rPr",xml_name(xml_children(r)))
    if (!is.null(font)) {
      f <- property(pr,"rFonts",setdiff(xml_name(xml_children(pr)),"rStyle"),c(ascii=font,hAnsi=font))
      for(k in c("asciiTheme","hAnsiTheme")) if(!is.na(xml_attr(f,paste0("w:",k),ns=word_ns)))
        xml_set_attr(f,paste0("w:",k),NA_character_,ns=word_ns)
    }
    if (!is.null(size)) property(pr,"sz",c("szCs","highlight","u","bdr","shd","vertAlign","lang"),c(val=round(size*2)))
  }
  if (!is.null(line) || !is.null(alignment)) for(p in xml_find_all(node,".//w:p",word_ns)) {
    pr <- property(p,"pPr",xml_name(xml_children(p)))
    if (!is.null(line)) property(pr,"spacing",c("ind","jc","rPr","sectPr"),
      c(line=round(240*line),lineRule="auto",before=0,after=0))
    if (!is.null(alignment)) property(pr,"jc",c("rPr","sectPr"),c(val=if(alignment=="justify") "both" else alignment))
  }
}
table_edit <- function(body,tables,repeat_header,allow_split,font,size,line_spacing,alignment,border) {
  for(t in select_nodes(xml_find_all(body,".//w:tbl[not(ancestor::w:tbl)]",word_ns),tables)) {
    rows <- xml_find_all(t,"./w:tr",word_ns)
    for(i in seq_along(rows)) {
      row <- rows[[i]]
      if (!is.null(allow_split) || !is.null(repeat_header)) {
        pr <- property(row,"trPr","tc")
        if(!is.null(allow_split)) property(pr,"cantSplit",c("trHeight","tblHeader","jc"),c(val=as.integer(!allow_split)))
        if(!is.null(repeat_header)) property(pr,"tblHeader","jc",c(val=as.integer(i==1 && repeat_header)))
      }
    }
    if (!is.null(border)) {
      stopifnot(border %in% c("three_line","none","grid"))
      xml_remove(xml_find_all(t,"./w:tr/w:tc/w:tcPr/w:tcBorders",word_ns))
      pr <- property(t,"tblPr",c("tblGrid","tr"))
      xml_remove(xml_find_all(pr,"./w:tblBorders",word_ns))
      b <- property(pr,"tblBorders",c("shd","tblLayout","tblCellMar","tblLook"))
      for(k in c("top","left","bottom","right","insideH","insideV")) {
        show <- border=="grid" || (border=="three_line" && k %in% c("top","bottom"))
        property(b,k,NULL,c(val=if(show) "single" else "nil",sz=8,color="000000"))
      }
      if(border=="three_line") for(cell in xml_find_all(t,"./w:tr[1]/w:tc",word_ns)) {
        cp <- property(cell,"tcPr",c("p","tbl"))
        property(property(cp,"tcBorders",c("shd","tcMar","vAlign")),"bottom",NULL,c(val="single",sz=6,color="000000"))
      }
    }
    text_properties(t,font,size,line_spacing,alignment)
  }
}
table_format <- function(path,output=NULL,tables="all",autofit="window",
                         repeat_header=TRUE,allow_split=FALSE,font=NULL,size=NULL,
                         line_spacing=NULL,border=NULL,alignment=NULL,overwrite=FALSE) {
  .edit_docx(path,output,autofit,page_border=FALSE,overwrite=overwrite,tables_selected=tables,
    edit=function(body,sections) table_edit(body,tables,repeat_header,allow_split,font,size,line_spacing,alignment,border))
}
format_docx <- function(path,output=NULL,autofit=c("window","content","fixed","keep"),
                        page_border=TRUE,border_color="556B2F",border_width=2,
                        border_distance=31,border_from=c("page","text"),a4=FALSE,
                        margins=NULL,overwrite=FALSE,style=NULL) {
  edit <- NULL
  if(!is.null(style)) {
    s <- read_style(style)
    a4 <- s$paper=="A4"
    margins <- s$margins
    page_border <- s$page_border
    border_color <- s$border_color
    edit <- function(body,sections) {
      text_properties(body,s$font,s$font_size,s$line_spacing,s$alignment)
      table_edit(body,"all",s$repeat_header,FALSE,s$font,s$table_font_size,s$table_spacing,NULL,NULL)
    }
  }
  .edit_docx(path,output,match.arg(autofit),page_border,border_color,border_width,
    border_distance,match.arg(border_from),a4,margins,overwrite,edit)
}
modify_word <- function(path,output,edit) .edit_docx(path,output,"keep",FALSE,edit=edit)
docx_font <- function(path,font,size=NULL,output=NULL)
  modify_word(path,output,function(body,sections) text_properties(body,font,size))
docx_spacing <- function(path,line,output=NULL)
  modify_word(path,output,function(body,sections) text_properties(body,line=line))
docx_margins <- function(path,top=1,right=1,bottom=1,left=1,gutter=0,output=NULL) {
  stopifnot(gutter>=0)
  .edit_docx(path,output,"keep",FALSE,margins=c(top,right,bottom,left),
    edit=function(body,sections) for(s in sections) property(s,"pgMar",NULL,c(gutter=round(1440*gutter))))
}
docx_page_border <- function(path,color="556B2F",output=NULL,...)
  format_docx(path,output,"keep",TRUE,color,...)
docx_orientation <- function(path,orientation="landscape",sections="all",output=NULL) {
  stopifnot(orientation %in% c("landscape","portrait"))
  idx <- sections
  modify_word(path,output,function(body,sections) for(s in select_nodes(sections,idx)) {
    p <- property(s,"pgSz",c("pgMar","pgBorders","cols","docGrid"))
    d <- as.numeric(c(xml_attr(p,"w:w",ns=word_ns),xml_attr(p,"w:h",ns=word_ns)))
    if(anyNA(d)) d <- c(11906,16838)
    d <- sort(d,decreasing=orientation=="landscape")
    property(s,"pgSz",NULL,c(w=d[1],h=d[2],orient=orientation))
  })
}
docx_save <- function(path,output) {
  validate_docx(path)
  if (!file.copy(path,output,overwrite=FALSE)) stop("Cannot save output.")
  invisible(output)
}
