fresh <- function(output) {
  if(length(output)!=1 || file.exists(output) || !dir.exists(dirname(output)))
    stop("Choose a new output file in an existing directory: ",output)
  output
}
page_index <- function(input,pages) {
  stopifnot(is.numeric(pages),length(pages)>0,all(pages %in% seq_len(qpdf::pdf_length(input))))
  as.integer(pages)
}
pdf_merge <- function(input,output) {
  stopifnot(length(input)>0,all(file.exists(input)))
  qpdf::pdf_combine(input,fresh(output))
}
pdf_extract <- function(input,pages,output)
  qpdf::pdf_subset(input,page_index(input,pages),fresh(output))
pdf_remove <- function(input,pages,output)
  pdf_extract(input,setdiff(seq_len(qpdf::pdf_length(input)),page_index(input,pages)),output)
pdf_rotate <- function(input,pages,output,angle=90) {
  stopifnot(angle %in% c(90,180,270))
  qpdf::pdf_rotate_pages(input,page_index(input,pages),angle,relative=TRUE,output=fresh(output))
}
pdf_compress <- function(input,output) qpdf::pdf_compress(input,fresh(output))
pdf_replace <- function(input,replacement,pages,output) {
  pages <- page_index(input,pages)
  stopifnot(!anyDuplicated(pages),length(pages)==qpdf::pdf_length(replacement))
  d <- tempfile()
  dir.create(d)
  on.exit(unlink(d,recursive=TRUE))
  parts <- vapply(seq_len(qpdf::pdf_length(input)),function(i) {
    j <- match(i,pages)
    dest <- file.path(d,paste0(i,".pdf"))
    if(is.na(j)) pdf_extract(input,i,dest) else pdf_extract(replacement,j,dest)
    dest
  },character(1))
  pdf_merge(parts,output)
}

raster_pages <- function(input,output,dpi,transform) {
  fresh(output)
  tmp <- tempfile(fileext=".pdf")
  on.exit(unlink(tmp))
  for(i in seq_len(qpdf::pdf_length(input))) {
    img <- transform(magick::image_read(pdftools::pdf_render_page(input,page=i,dpi=dpi)))
    size <- magick::image_info(img)
    if(i==1) {
      dims <- c(size$width,size$height)
      grDevices::pdf(tmp,width=dims[1]/dpi,height=dims[2]/dpi)
      dev <- grDevices::dev.cur()
      on.exit(if(dev %in% grDevices::dev.list()) grDevices::dev.off(dev),add=TRUE,after=FALSE)
    }
    grid::grid.newpage()
    grid::grid.raster(grDevices::as.raster(img),width=min(1,(size$width/size$height)/(dims[1]/dims[2])),
                      height=min(1,(size$height/size$width)/(dims[2]/dims[1])))
  }
  grDevices::dev.off(dev)
  if(!file.copy(tmp,output)) stop("Cannot save PDF.")
  invisible(output)
}
pdf_crop <- function(input,output,margins,unit="mm",dpi=300) {
  stopifnot(unit %in% c("mm","cm","in","px"),length(margins) %in% c(1,4),all(margins>=0))
  m <- round(rep_len(margins,4)*switch(unit,mm=dpi/25.4,cm=dpi/2.54,"in"=dpi,px=1))
  raster_pages(input,output,dpi,function(img) {
    s <- magick::image_info(img)
    w <- s$width-m[2]-m[4]
    h <- s$height-m[1]-m[3]
    stopifnot(w>0,h>0)
    magick::image_crop(img,magick::geometry_area(w,h,m[4],m[1]))
  })
}
pdf_trim <- function(input,output,dpi=300,fuzz=0)
  raster_pages(input,output,dpi,function(img) magick::image_trim(img,fuzz=fuzz))

figure_resize <- function(input,output,width)
  magick::image_write(magick::image_resize(magick::image_read(input),paste0(width,"x")),fresh(output),format=tools::file_ext(output))
figure_trim <- function(input,output,fuzz=0)
  magick::image_write(magick::image_trim(magick::image_read(input),fuzz=fuzz),fresh(output),format=tools::file_ext(output))
figure_label <- function(input,output,label,size=30,color="black")
  magick::image_write(magick::image_annotate(magick::image_read(input),label,size=size,color=color,
    gravity="northwest",location="+10+10"),fresh(output),format=tools::file_ext(output))
figure_combine <- function(input,output,columns=2,geometry="800x800+5+5")
  magick::image_write(magick::image_montage(magick::image_read(input),
    tile=paste0(columns,"x"),geometry=geometry),fresh(output),format=tools::file_ext(output))
figure_dpi <- function(input,width) magick::image_info(magick::image_read(input))$width/width
figure_audit <- function(input,width,min_dpi=300) {
  info <- magick::image_info(magick::image_read(input))
  stopifnot(nrow(info)==length(input),all(width>0))
  data.frame(file=input,width=info$width,height=info$height,bytes=file.size(input),
             dpi=info$width/width,pass=info$width/width>=min_dpi)
}
figure_export <- function(plot,filename,width=6.5,height=4,dpi=600,formats=c("png","tiff","pdf")) {
  outputs <- paste(filename,formats,sep=".")
  stopifnot(!any(file.exists(outputs)),!anyDuplicated(outputs))
  for(f in outputs) ggplot2::ggsave(f,plot=plot,width=width,height=height,dpi=dpi,units="in")
  invisible(outputs)
}

pdf_bookmarks <- function(input,pages,titles,output) {
  tool <- Sys.which("pdftk")
  if(!nzchar(tool)) stop("Install pdftk on PATH for bookmark updates.")
  pages <- page_index(input,pages)
  stopifnot(length(pages)==length(titles),!any(grepl("[\r\n]",titles)))
  info <- tempfile()
  on.exit(unlink(info))
  writeLines(enc2utf8(sprintf("BookmarkBegin\nBookmarkTitle: %s\nBookmarkLevel: 1\nBookmarkPageNumber: %d",
                             titles,pages)),info,useBytes=TRUE)
  status <- system2(tool,c(shQuote(input),"update_info_utf8",shQuote(info),"output",shQuote(fresh(output))))
  if(status!=0 || !file.exists(output)) stop("Bookmark update failed.")
  invisible(output)
}
