read_main <- function(path) {
  validate_docx(path)
  d <- tempfile()
  on.exit(unlink(d,recursive=TRUE))
  zip::unzip(path,files="word/document.xml",exdir=d)
  read_xml(file.path(d,"word/document.xml"),options="NONET")
}
paragraph <- function(parent,text) {
  p <- xml_add_child(parent,"w:p")
  xml_set_text(xml_add_child(xml_add_child(p,"w:r"),"w:t"),as.character(text))
  p
}
field <- function(p,instruction) {
  f <- xml_add_child(p,"w:fldSimple")
  xml_set_attr(f,"w:instr",instruction,ns=word_ns)
  xml_set_attr(f,"w:dirty","true",ns=word_ns)
  xml_set_text(xml_add_child(xml_add_child(f,"w:r"),"w:t"),"Update field")
}
rel_ns <- "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
add_part <- function(body,sections,root,kind,text,page=FALSE,watermark=FALSE) {
  relfile <- file.path(root,"word","_rels","document.xml.rels")
  typesfile <- file.path(root,"[Content_Types].xml")
  rel <- read_xml(relfile,options="NONET")
  types <- read_xml(typesfile,options="NONET")
  i <- 1L
  repeat {
    id <- paste0("rThor",i)
    name <- paste0(kind,"Thor",i,".xml")
    dst <- file.path(root,"word",name)
    if(!file.exists(dst) && !id %in% xml_attr(xml_children(rel),"Id")) break
    i <- i+1L
  }
  tag <- if(kind=="header") "hdr" else "ftr"
  part <- read_xml(sprintf('<w:%s xmlns:w="%s"/>',tag,word_ns))
  p <- paragraph(part,text)
  if(page) field(p," PAGE ")
  if(watermark) {
    xml_remove(xml_children(p))
    shape <- read_xml(paste0('<w:r xmlns:w="',word_ns,'" xmlns:v="urn:schemas-microsoft-com:vml">',
      '<w:pict><v:shape id="ThorWatermark" style="position:absolute;width:420pt;height:85pt;rotation:315;z-index:-1;mso-position-horizontal:center;mso-position-horizontal-relative:page;mso-position-vertical:center;mso-position-vertical-relative:page" fillcolor="#DDDDDD" stroked="f" path="m0,0l21600,0,21600,21600,0,21600xe"><v:path textpathok="t"/><v:textpath on="t" fitshape="t"/></v:shape></w:pict></w:r>'))
    xml_set_attr(xml_find_first(shape,"//*[local-name()='textpath']"),"string",text)
    xml_add_child(p,xml_root(shape))
  }
  write_xml(part,dst)
  xml_add_child(rel,"Relationship",Id=id,Type=paste0(rel_ns,"/",kind),Target=name)
  xml_add_child(types,"Override",PartName=paste0("/word/",name),
                ContentType=paste0("application/vnd.openxmlformats-officedocument.wordprocessingml.",kind,"+xml"))
  write_xml(rel,relfile)
  write_xml(types,typesfile)
  for(s in sections) {
    key <- paste0(kind,"Reference")
    xml_remove(xml_find_all(s,paste0("./w:",key,"[@w:type='default']"),word_ns))
    ref <- read_xml(sprintf('<w:%s xmlns:w="%s" xmlns:r="%s" w:type="default" r:id="%s"/>',key,word_ns,rel_ns,id))
    xml_add_child(s,xml_root(ref),.where=0)
  }
}
docx_header <- function(path,text,output=NULL)
  modify_word(path,output,function(body,sections,root) add_part(body,sections,root,"header",text))
docx_footer <- function(path,text,output=NULL,page=FALSE)
  modify_word(path,output,function(body,sections,root) add_part(body,sections,root,"footer",text,page))
docx_watermark <- function(path,text="DRAFT",output=NULL)
  modify_word(path,output,function(body,sections,root) add_part(body,sections,root,"header",text,watermark=TRUE))
docx_page_number <- function(path,sections="all",format="decimal",start=1,output=NULL,footer=TRUE) {
  idx <- sections
  stopifnot(format %in% c("decimal","lowerRoman","upperRoman"),start>=1)
  modify_word(path,output,function(body,sections,root) {
    selected <- select_nodes(sections,idx)
    if(footer) add_part(body,selected,root,"footer","",TRUE)
    for(i in seq_along(selected)) {
      pr <- property(selected[[i]],"pgNumType",c("cols","vAlign","titlePg","docGrid"),c(fmt=format))
      xml_set_attr(pr,"w:start",if(i==1) as.character(start) else NA_character_,ns=word_ns)
    }
  })
}
thesis_pagination <- function(path,main_section=2,output=NULL) {
  n <- length(xml_find_all(read_main(path),"//w:body/w:sectPr | //w:pPr/w:sectPr",word_ns))
  stopifnot(main_section>=2,main_section<=n)
  tmp <- tempfile(fileext=".docx")
  on.exit(unlink(tmp))
  docx_page_number(path,seq_len(main_section-1),"lowerRoman",1,tmp)
  docx_page_number(tmp,main_section:n,"decimal",1,output)
}
docx_remove_blank <- function(path,output=NULL)
  modify_word(path,output,function(body,sections) {
    xml_remove(xml_find_all(body,"./w:p[not(*) and not(normalize-space()) and preceding-sibling::*[1][self::w:p[not(*) and not(normalize-space())]]]",word_ns))
  })
insert_index <- function(path,output,title,instruction) {
  modify_word(path,output,function(body,sections) {
    first <- xml_children(body)[[1]]
    h <- xml_add_sibling(first,"w:p",.where="before")
    xml_set_text(xml_add_child(xml_add_child(h,"w:r"),"w:t"),title)
    field(xml_add_sibling(first,"w:p",.where="before"),instruction)
  })
}
thesis_toc <- function(path,output=NULL) insert_index(path,output,"Table of contents",' TOC \\o "1-3" \\h ')
thesis_lot <- function(path,output=NULL) insert_index(path,output,"List of tables",' TOC \\c "Table" \\h ')
thesis_lof <- function(path,output=NULL) insert_index(path,output,"List of figures",' TOC \\c "Figure" \\h ')
thesis_abbreviations <- function(path) {
  lines <- xml_text(xml_find_all(read_main(path),"//w:p",word_ns))
  sort(unique(matches(lines,"\\b[A-Z][A-Z0-9-]{1,11}\\b")))
}
thesis_frontmatter <- function(path,output) {
  tmp <- replicate(2,tempfile(fileext=".docx"))
  on.exit(unlink(tmp))
  thesis_lof(path,tmp[1])
  thesis_lot(tmp[1],tmp[2])
  thesis_toc(tmp[2],output)
}
thesis_signature <- function(path,images,output,width=6,height=9) {
  fresh(output)
  x <- officer::read_docx(path)
  for(img in images) {
    x <- officer::body_add_break(x)
    x <- officer::body_add_img(x,normalizePath(img,mustWork=TRUE),width=width,height=height)
  }
  print(x,target=output)
}
thesis_annexure <- function(path,files,output) {
  fresh(output)
  x <- officer::read_docx(path)
  for(i in seq_along(files)) {
    x <- officer::body_add_break(x)
    x <- officer::body_add_par(x,paste("Annexure",i))
    x <- officer::body_add_docx(x,normalizePath(files[i],mustWork=TRUE))
  }
  print(x,target=output)
}
