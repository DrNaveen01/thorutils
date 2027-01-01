table_autofit <- function(path,autofit="window",tables="all",output=NULL)
  table_format(path,output,tables,autofit,NULL,NULL)
table_repeat_header <- function(path,tables="all",output=NULL)
  table_format(path,output,tables,"keep",TRUE,NULL)
table_prevent_split <- function(path,tables="all",output=NULL)
  table_format(path,output,tables,"keep",NULL,FALSE)
table_font <- function(path,font="Times New Roman",size=11,tables="all",output=NULL)
  table_format(path,output,tables,"keep",NULL,NULL,font,size)
table_border <- function(path,border="three_line",tables="all",output=NULL)
  table_format(path,output,tables,"keep",NULL,NULL,border=border)
table_spacing <- function(path,line=1,tables="all",output=NULL)
  table_format(path,output,tables,"keep",NULL,NULL,line_spacing=line)
table_alignment <- function(path,alignment="center",tables="all",output=NULL)
  table_format(path,output,tables,"keep",NULL,NULL,alignment=alignment)
table_width <- function(path,widths,tables="all",output=NULL) {
  stopifnot(all(widths>0),length(widths)>0)
  modify_word(path,output,function(body,sections) {
    for(tab in select_nodes(xml_find_all(body,"./w:tbl",word_ns),tables)) {
      cols <- xml_find_all(tab,"./w:tblGrid/w:gridCol",word_ns)
      if(!length(cols)) {
        grid <- property(tab,"tblGrid","tr")
        for(i in seq_along(widths)) xml_add_child(grid,"w:gridCol")
        cols <- xml_children(grid)
      }
      stopifnot(length(cols)==length(widths))
      w <- round(widths*1440)
      pr <- property(tab,"tblPr",c("tblGrid","tr"))
      property(pr,"tblW",c("jc","tblBorders","tblLayout","tblLook"),c(w=sum(w),type="dxa"))
      property(pr,"tblLayout",c("tblCellMar","tblLook"),c(type="fixed"))
      for(j in seq_along(cols)) xml_set_attr(cols[[j]],"w:w",as.character(w[j]),ns=word_ns)
      for(row in xml_find_all(tab,"./w:tr",word_ns)) {
        cells <- xml_find_all(row,"./w:tc",word_ns)
        if(length(cells)!=length(w)) stop("Use an unmerged, rectangular table.")
        for(j in seq_along(cells)) property(property(cells[[j]],"tcPr",c("p","tbl")),"tcW",
          c("gridSpan","vMerge","tcBorders","shd","vAlign"),c(w=w[j],type="dxa"))
      }
    }
  })
}
caption_nodes <- function(path,output,selector,kind,captions) {
  modify_word(path,output,function(body,sections) {
    nodes <- xml_find_all(body,selector,word_ns)
    stopifnot(length(nodes)==length(captions))
    for(i in seq_along(nodes)) {
      p <- xml_add_sibling(nodes[[i]],"w:p",.where=if(kind=="Table") "before" else "after")
      property(xml_add_child(p,"w:pPr"),"pStyle",NULL,c(val="Caption"))
      xml_set_text(xml_add_child(xml_add_child(p,"w:r"),"w:t"),paste0(kind,"\u00a0"))
      field(p,paste("SEQ",kind))
      xml_set_text(xml_add_child(xml_add_child(p,"w:r"),"w:t"),paste0(". ",captions[i]))
    }
  })
}
table_caption <- function(path,captions,output=NULL)
  caption_nodes(path,output,"./w:tbl","Table",captions)
docx_figure_caption <- function(path,captions,output=NULL)
  caption_nodes(path,output,"./w:p[.//w:drawing]","Figure",captions)
docx_figure_fit <- function(path,width=6,output=NULL) {
  stopifnot(width>0)
  modify_word(path,output,function(body,sections) {
    for(pic in xml_find_all(body,".//w:drawing",word_ns)) {
      nodes <- xml_find_all(pic,".//*[local-name()='extent' or local-name()='ext'][@cx and @cy]")
      if(!length(nodes)) next
      ratio <- width*914400/as.numeric(xml_attr(nodes[[1]],"cx"))
      if(ratio<1) for(key in c("cx","cy"))
        xml_set_attr(nodes,key,sprintf("%.0f",as.numeric(xml_attr(nodes,key))*ratio))
    }
  })
}
section_break <- function(tab,where,source,landscape) {
  p <- xml_add_sibling(tab,"w:p",.where=where)
  s <- xml_add_child(xml_add_child(p,"w:pPr"),source)
  property(s,"type",c("pgSz","pgMar","pgBorders","cols"),c(val="nextPage"))
  if(landscape) property(s,"pgSz",c("pgMar","pgBorders","cols"),c(w=16838,h=11906,orient="landscape"))
}
table_landscape <- function(path,tables="all",output=NULL) {
  modify_word(path,output,function(body,sections) {
    for(t in select_nodes(xml_find_all(body,"./w:tbl",word_ns),tables)) {
      src <- xml_find_first(t,"following::w:sectPr[1]",word_ns)
      section_break(t,"before",src,FALSE)
      section_break(t,"after",src,TRUE)
    }
  })
}
