#' Export selected PDF pages as PNG images
#' @rdname pdf_to_png
#' @export
pdf_to_png <- function(file, pages, names, dpi = 300, output_dir = "images",
                       crop = "auto", pad_mm = 3, threshold = 215,
                       edge_mm = 1.5) {
  required <- c("pdftools", "magick")
  available <- vapply(required, requireNamespace, logical(1), quietly = TRUE)
  if (!all(available)) {
    stop("Install these packages to export PDF pages: ",
         paste(required[!available], collapse = ", "), call. = FALSE)
  }
  if (length(file) != 1L || !file.exists(file)) stop("Supply an existing PDF.")
  n <- pdftools::pdf_info(file)$pages
  if (!length(pages) || !is.numeric(pages) || any(!pages %in% seq_len(n))) {
    stop("Page numbers must be integers within the PDF.", call. = FALSE)
  }
  if (!is.character(names) || length(names) != length(pages) ||
      anyNA(names) || any(!nzchar(names))) {
    stop("Supply one nonempty filename per page.", call. = FALSE)
  }
  stopifnot(length(dpi) == 1L, is.finite(dpi), dpi > 0,
            length(threshold) == 1L, is.finite(threshold), threshold > 0, threshold < 255,
            length(pad_mm) == 1L, is.finite(pad_mm), pad_mm >= 0,
            length(edge_mm) == 1L, is.finite(edge_mm), edge_mm >= 0)
  if (is.numeric(crop)) {
    if (length(crop) != 4L || any(!is.finite(crop)) || any(crop < 0)) {
      stop("Supply four nonnegative crop margins in millimetres.", call. = FALSE)
    }
  } else {
    crop <- match.arg(crop, c("auto", "none"))
  }
  paths <- file.path(output_dir, paste0(tools::file_path_sans_ext(names), ".png"))
  if (anyDuplicated(tolower(paths))) stop("Duplicate output filenames.")
  for (parent in unique(dirname(paths))) {
    dir.create(parent, recursive = TRUE, showWarnings = FALSE)
    if (!dir.exists(parent)) stop("Cannot create output directory: ", parent)
  }
  staged <- vapply(dirname(paths), function(parent) {
    tempfile(".pdf-page-", tmpdir = parent, fileext = ".png")
  }, character(1), USE.NAMES = FALSE)
  on.exit(unlink(staged), add = TRUE)

  detect <- function(page) {
    preview_dpi <- 120
    preview <- magick::image_read_pdf(file, pages = page, density = preview_dpi)
    gray <- magick::image_data(preview, channels = "gray")
    w <- dim(gray)[2L]
    h <- dim(gray)[3L]
    ink <- matrix(as.integer(gray), nrow = w, ncol = h) < threshold
    edge <- round(edge_mm * preview_dpi / 25.4)
    if (2 * edge >= min(w, h)) stop("edge_mm is too large.")
    if (edge > 0) {
      ink[c(seq_len(edge), w + 1L - seq_len(edge)), ] <- FALSE
      ink[, c(seq_len(edge), h + 1L - seq_len(edge))] <- FALSE
    }
    x <- which(rowSums(ink) >= 3L)
    y <- which(colSums(ink) >= 3L)
    if (!length(x) || !length(y)) {
      warning("No content detected on page ", page, ". Keeping the full page.",
              call. = FALSE)
      return(rep(0, 4L))
    }
    gaps <- c(min(x) - 1L, min(y) - 1L, w - max(x), h - max(y))
    pmax(0, gaps - ceiling(pad_mm * preview_dpi / 25.4)) / c(w, h, w, h)
  }

  for (i in seq_along(pages)) {
    page <- pages[i]
    img <- magick::image_read_pdf(file, pages = page, density = dpi)
    size <- magick::image_info(img)
    w <- size$width
    h <- size$height
    margins <- if (identical(crop, "auto")) {
      floor(detect(page) * c(w, h, w, h))
    } else if (is.numeric(crop)) {
      round(crop * dpi / 25.4)
    } else {
      rep(0, 4L)
    }
    width <- w - margins[1L] - margins[3L]
    height <- h - margins[2L] - margins[4L]
    if (min(width, height) <= 0) {
      stop("Crop margins exceed the dimensions of page ", page, ".", call. = FALSE)
    }
    if (any(margins > 0)) {
      area <- magick::geometry_area(width, height, margins[1L], margins[2L])
      img <- magick::image_crop(img, geometry = area, repage = TRUE)
    }
    magick::image_write(img, path = staged[i], format = "png",
                        density = paste0(dpi, "x", dpi))
  }

  published <- file.copy(staged, paths, overwrite = TRUE)
  if (!all(published)) {
    stop("Could not write: ", paste(paths[!published], collapse = ", "),
         call. = FALSE)
  }
  invisible(paths)
}

#' @rdname pdf_to_png
#' @export
signature_pages <- function(file = "assets/signatutres.pdf", pages = 1:6,
                            names = c("hod", "guide", "co1", "co2", "co3", "candidate"),
                            dpi = 600, output_dir = "images") {
  pdf_to_png(file, pages, names, dpi, output_dir, crop = rep(25.4, 4L))
}
