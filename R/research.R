qmd_files <- function(project) {
  x <- if(length(project)==1 && dir.exists(project))
    list.files(project,"[.]qmd$",recursive=TRUE,full.names=TRUE) else project
  x <- x[!grepl("(^|/)(_book|_site|_freeze|renv|node_modules)/",x)]
  if(!length(x) || !all(file.exists(x))) stop("No readable Quarto sources.")
  x
}
prose <- function(path) {
  lines <- readLines(path,warn=FALSE,encoding="UTF-8")
  fence <- grepl("^\\s*(~~~|```)",lines)
  lines <- lines[!fence & cumsum(fence)%%2==0]
  gsub("`[^`]*`","",lines)
}
matches <- function(lines,pattern) unlist(regmatches(lines,gregexpr(pattern,lines,perl=TRUE)),use.names=FALSE)
citation_extract <- function(project=".") {
  keys <- matches(unlist(lapply(qmd_files(project),prose)),
    "(?<![[:alnum:]_.])@[[:alnum:]_]+(?:[.:/+_-][[:alnum:]_]+)*")
  keys <- sub("^@","",keys)
  unique(keys[!grepl("^(fig|tbl|eq|sec|lst|thm|exr|app|alg|lem|tip|nte|wrn|imp|cau)-",keys)])
}
bib_table <- function(path) {
  if(file.exists(path) && file.size(path)==0) return(data.frame(key=character(),title=character(),year=character(),doi=character(),pmid=character()))
  b <- bibtex::read.bib(path)
  field <- function(n) vapply(unclass(b),function(e) {
    x <- e[[n]]
    if(is.null(x)) "" else paste(as.character(x),collapse=" ")
  },character(1))
  data.frame(key=names(b),title=field("title"),year=field("year"),
             doi=sub("^(https?://(dx[.])?doi[.]org/|doi:\\s*)","",tolower(trimws(field("doi")))),
             pmid=trimws(field("pmid")))
}
duplicate_rows <- function(b) {
  title <- gsub("[^[:alnum:]]","",tolower(b$title))
  dup <- function(x) nzchar(x) & (duplicated(x) | duplicated(x,fromLast=TRUE))
  b[dup(b$doi)|dup(b$pmid)|dup(title)|dup(b$key),,drop=FALSE]
}
citation_duplicates <- function(bibliography="ref.bib") duplicate_rows(bib_table(bibliography))
bib_audit <- function(bibliography="ref.bib") {
  b <- bib_table(bibliography)
  list(entries=b,duplicates=duplicate_rows(b),incomplete=b[!nzchar(b$title)|!nzchar(b$year),,drop=FALSE])
}
citation_check <- function(project=".",bibliography=file.path(project,"ref.bib")) {
  used <- citation_extract(project)
  b <- bib_audit(bibliography)
  result <- list(missing=setdiff(used,b$entries$key),unused=setdiff(b$entries$key,used),duplicates=b$duplicates)
  result$summary <- vapply(result,NROW,integer(1))
  result
}
citation_unused <- function(project=".",bibliography=file.path(project,"ref.bib"))
  citation_check(project,bibliography)$unused
citation_after_period <- function(output="citations-after-period.lua") {
  src <- system.file("quarto","citations-after-period.lua",package="thorutils",mustWork=TRUE)
  if(!file.copy(src,fresh(output))) stop("Cannot copy citation filter.")
  invisible(output)
}
bib_subset <- function(input,keys,output) {
  b <- bibtex::read.bib(input)
  stopifnot(length(keys)>0,all(keys %in% names(b)))
  bibtex::write.bib(b[match(keys,names(b))],fresh(output))
  invisible(output)
}
bib_merge <- function(input,output) {
  b <- lapply(input,bibtex::read.bib)
  if(anyDuplicated(unlist(lapply(b,names)))) stop("Resolve duplicate keys before merging.")
  bibtex::write.bib(do.call(c,b),fresh(output))
  invisible(output)
}
bib_clean <- function(input,output) {
  b <- bibtex::read.bib(input)
  for(i in seq_along(b)) {
    if(length(b[[i]]$doi)) b[[i]]$doi <- sub("^https?://(dx[.])?doi[.]org/","",trimws(b[[i]]$doi),ignore.case=TRUE)
  }
  bibtex::write.bib(b,fresh(output))
  invisible(output)
}
bib_convert <- function(input,output) {
  stopifnot(tools::file_ext(output) %in% c("bib","json","biblatex"))
  pandoc <- Sys.which("pandoc")
  if(!nzchar(pandoc)) stop("Install Pandoc on PATH.")
  fmt <- switch(tools::file_ext(output),bib="bibtex",json="csljson",biblatex="biblatex")
  status <- system2(pandoc,c(shQuote(input),"-t",fmt,"-o",shQuote(fresh(output))))
  if(status!=0) stop("Pandoc conversion failed.")
  invisible(output)
}

quarto_yaml <- function(title,format=c("docx","pdf"),chapters=NULL,bibliography=NULL) {
  y <- list(format=stats::setNames(as.list(rep("default",length(format))),format),bibliography=bibliography)
  if(is.null(chapters)) y$title <- title else {
    y$project <- list(type="book")
    y$book <- list(title=title,chapters=as.list(chapters))
  }
  yaml::as.yaml(y[!vapply(y,is.null,logical(1))])
}
scaffold <- function(project,title,chapters,format,bibliography,citation_style) {
  if(file.exists(project)) stop("Choose a new project directory.")
  if(!is.null(citation_style) && !file.exists(citation_style)) stop("Supply a local CSL file.")
  dir.create(project,recursive=TRUE)
  for(d in c("R","data","images","filters","templates")) dir.create(file.path(project,d))
  files <- c("index.qmd",sprintf("%02d_%s.qmd",seq_along(chapters),chapters))
  y <- quarto_yaml(title,format,if(length(chapters)) files,basename(bibliography))
  if(!is.null(citation_style)) {
    file.copy(citation_style,project)
    y <- paste0(y,"csl: ",basename(citation_style),"\n")
  }
  writeLines(y,file.path(project,"_quarto.yml"))
  if(file.exists(bibliography)) file.copy(bibliography,project) else file.create(file.path(project,basename(bibliography)))
  writeLines(if(length(chapters)) "# Preface {.unnumbered}" else paste("#",title),file.path(project,files[1]))
  for(i in seq_along(chapters)) writeLines(paste("#",tools::toTitleCase(gsub("_"," ",chapters[i]))),file.path(project,files[i+1]))
  file.create(file.path(project,"R",c("01_cleaning.R","02_labels.R")))
  citation_after_period(file.path(project,"filters","citations-after-period.lua"))
  invisible(normalizePath(project))
}
quarto_thesis <- function(project,institution="",degree="",format=c("docx","pdf"),
                          bibliography="ref.bib",citation_style=NULL)
  scaffold(project,trimws(paste(basename(project),degree,institution)),
    c("introduction","objectives","review_of_literature","methodology","results","discussion",
      "conclusion","recommendations","summary","references","annexures"),format,bibliography,citation_style)
quarto_manuscript <- function(project,format="docx",bibliography="ref.bib") {
  p <- scaffold(project,basename(project),character(),format,bibliography,NULL)
  writeLines(paste("##",c("Abstract","Introduction","Methods","Results","Discussion","References")),file.path(p,"index.qmd"))
  invisible(p)
}
quarto_protocol <- function(project,format="docx",bibliography="ref.bib")
  scaffold(project,basename(project),c("rationale","objectives","methods","analysis","ethics","references"),format,bibliography,NULL)
quarto_chunks <- function(project=".") {
  f <- qmd_files(project)
  stats::setNames(lapply(f,function(p) matches(paste(readLines(p,warn=FALSE),collapse="\n"),
    "(?ms)^```\\{[rR][^}]*\\}.*?^```[ \\t]*$")),f)
}
quarto_check <- function(project=".") {
  x <- unlist(lapply(qmd_files(project),readLines,warn=FALSE))
  labs <- sub("^(.*label:\\s*|\\{#)","",matches(x,"(?:#\\|\\s*label:\\s*|\\{#)[\\w-]+"))
  refs <- sub("^@","",matches(x,"@(?:fig|tbl|sec|eq|lst)-[\\w-]+"))
  list(duplicate_labels=unique(labs[duplicated(labs)]),unresolved=setdiff(refs,labs),
       citations=if(file.exists(file.path(project,"ref.bib"))) citation_check(project))
}
quarto_clean <- function(project=".",dry_run=TRUE) {
  paths <- file.path(project,c(".quarto","_freeze"))
  paths <- paths[dir.exists(paths)]
  if(!dry_run && length(paths)) unlink(paths,recursive=TRUE)
  paths
}
quarto_bundle <- function(project,output,files) {
  stopifnot(length(files)>0,all(file.exists(file.path(project,files))),
            !any(dir.exists(file.path(project,files))),!any(grepl("(^/|:|\\\\|(^|/)\\.\\.(/|$))",files)))
  zip::zipr(file.path(normalizePath(dirname(fresh(output))),basename(output)),files,root=project,mode="mirror")
}
quarto_render <- function(project=".",format="docx",...) quarto::quarto_render(project,output_format=format,...)
quarto_reference <- function(output,style=thor_style()) {
  tmp <- tempfile(fileext=".docx")
  on.exit(unlink(tmp))
  print(officer::read_docx(),target=tmp)
  format_docx(tmp,output,style=style)
}
