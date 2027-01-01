word_ns <- c(w = "http://schemas.openxmlformats.org/wordprocessingml/2006/main")

# Insert a property before the first later element in the schema.
property <- function(parent, name, later, attrs = NULL) {
  node <- xml_find_first(parent, paste0("./w:", name), word_ns)
  if (inherits(node, "xml_missing")) {
    children <- xml_children(parent)
    pos <- which(xml_name(children) %in% later)
    tag <- paste0("w:", name)
    node <- if (length(pos)) xml_add_sibling(children[[pos[1]]], tag,
                                             .where = "before") else
      xml_add_child(parent, tag)
  }
  for (key in names(attrs))
    xml_set_attr(node, paste0("w:", key), as.character(attrs[[key]]), ns = word_ns)
  node
}

.edit_docx <- function(path, output = NULL, autofit = c("window", "content",
                        "fixed", "keep"), page_border = TRUE,
                        border_color = "556B2F", border_width = 2,
                        border_distance = 31, border_from = c("page", "text"),
                        a4 = FALSE, margins = NULL, overwrite = FALSE, edit = NULL, tables_selected = "all") {
  autofit <- match.arg(autofit)
  border_from <- match.arg(border_from)
  files <- validate_docx(path)
  path <- normalizePath(path, mustWork = TRUE)
  if (is.null(output)) output <- paste0(tools::file_path_sans_ext(path), "-formatted.docx")
  stopifnot(length(path) == 1L, length(output) == 1L,
            all(grepl("[.]docx$", c(path, output), ignore.case = TRUE)),
            dir.exists(dirname(output)), !dir.exists(output))
  if (file.exists(output) && !isTRUE(overwrite)) stop("Output exists. Set overwrite = TRUE to replace it.")
  border_color <- sub("^#", "", border_color)
  stopifnot(length(border_color) == 1L, grepl("^[0-9a-fA-F]{6}$", border_color),
            length(border_width) == 1L, is.numeric(border_width),
            border_width >= 0.25, border_width <= 12,
            length(border_distance) == 1L, is.numeric(border_distance),
            border_distance %in% 0:31)
  if (!is.null(margins))
    stopifnot(is.numeric(margins), length(margins) %in% c(1,4),
              all(is.finite(margins) & margins >= 0))
  root <- tempfile()
  dir.create(root)
  tmp <- tempfile(tmpdir = normalizePath(dirname(output)), fileext = ".docx")
  on.exit(unlink(c(root, tmp), recursive = TRUE), add = TRUE)
  zip::unzip(path, exdir = root)
  main <- file.path(root, "word", "document.xml")
  doc <- read_xml(main, options = "NONET")
  body <- xml_find_first(doc, "/w:document/w:body", word_ns)
  if (inherits(body, "xml_missing") || !identical(unname(as.character(xml_ns(doc)["w"])), unname(word_ns)))
    stop("Expected a Word document with the standard w namespace.")
  sections <- xml_find_all(body, "./w:sectPr | .//w:pPr/w:sectPr", word_ns)
  if (!length(sections)) sections <- list(xml_add_child(body, "w:sectPr"))
  after <- c("lnNumType","pgNumType","cols","formProt","vAlign","noEndnote",
             "titlePg","textDirection","bidi","rtlGutter","docGrid","printerSettings","sectPrChange")
  for (s in sections) {
    if (a4) {
      size <- property(s, "pgSz", c("pgMar","paperSrc","pgBorders",after))
      landscape <- identical(xml_attr(size,"w:orient", ns = word_ns), "landscape")
      dims <- c(11906,16838)
      if (landscape) dims <- rev(dims)
      property(s, "pgSz", NULL, c(w = dims[1], h = dims[2]))
    }
    if (!is.null(margins)) {
      mar <- property(s, "pgMar", c("paperSrc","pgBorders",after))
      for (k in c("header","footer","gutter"))
        if (is.na(xml_attr(mar, paste0("w:", k), ns = word_ns)))
          xml_set_attr(mar, paste0("w:", k), if (k == "gutter") "0" else "720", ns = word_ns)
      property(s, "pgMar", NULL, stats::setNames(round(rep_len(margins,4)*1440),
                                                 c("top","right","bottom","left")))
    }
    if (isTRUE(page_border)) {
      xml_remove(xml_find_all(s, "./w:pgBorders", word_ns))
      b <- property(s, "pgBorders", after, c(offsetFrom = border_from, display = "allPages"))
      for (side in c("top","left","bottom","right"))
        property(b, side, NULL, c(val = "single", sz = round(border_width*8),
                                   space = border_distance, color = toupper(border_color)))
    }
  }
  if (autofit != "keep") {
    tables <- xml_find_all(body, ".//w:tbl[not(ancestor::w:tbl)]", word_ns)
    for (tab in select_nodes(tables, tables_selected)) {
      pr <- property(tab, "tblPr", c("tblGrid","tr"))
      tail_tags <- c("tblCellMar","tblLook","tblCaption","tblDescription","tblPrChange")
      if (autofit != "fixed") {
        width <- if (autofit == "window") c(type = "pct", w = "5000") else c(type = "auto", w = "0")
        property(pr, "tblW", c("jc","tblCellSpacing","tblInd","tblBorders","shd","tblLayout",tail_tags), width)
        xml_remove(xml_find_all(tab, "./w:tr/w:tc/w:tcPr/w:tcW", word_ns))
      }
      property(pr, "tblLayout", tail_tags, c(type = if (autofit == "fixed") "fixed" else "autofit"))
    }
  }
  if (!is.null(edit)) {
    if (length(formals(edit)) == 3L) edit(body, sections, root) else edit(body, sections)
  }
  write_xml(doc, main, options = "as_xml")
  zip::zipr(tmp, list.files(root, recursive = TRUE, all.files = TRUE),
            root = root, mode = "mirror", include_directories = FALSE)
  if (!all(files[!endsWith(files,"/")] %in% zip::zip_list(tmp)$filename))
    stop("Archive check failed.")
  if (!file.copy(tmp, output, overwrite = overwrite)) stop("Could not write output. Close it in Word.")
  invisible(normalizePath(output))
}

autofit_docx <- function(path, output = NULL, autofit = "window", overwrite = FALSE) {
  format_docx(path, output, autofit, page_border = FALSE, overwrite = overwrite)
}

format_quarto <- function(...) {
  paths <- strsplit(Sys.getenv("QUARTO_PROJECT_OUTPUT_FILES"), "\\r?\\n")[[1]]
  paths <- paths[grepl("[.]docx$", paths, ignore.case = TRUE)]
  for (f in paths) format_docx(f, output = f, overwrite = TRUE, ...)
  invisible(paths)
}
