if (requireNamespace("pdftools", quietly = TRUE) &&
    requireNamespace("magick", quietly = TRUE)) {
  output <- tempfile("thorutils-pages-")
  dir.create(output)
  pdf <- file.path(output, "sample.pdf")
  grDevices::pdf(pdf, width = 4, height = 4)
  for (page in 1:2) {
    graphics::plot.new()
    graphics::text(0.5, 0.5, paste("Page", page))
  }
  grDevices::dev.off()

  full <- thorutils::pdf_to_png(pdf, c(2, 1), c("second.png", "first"),
                                 dpi = 100, output_dir = output, crop = "none")
  trim <- thorutils::signature_pages(pdf, 1, "signature", dpi = 100,
                                     output_dir = output)
  stopifnot(identical(basename(full), c("second.png", "first.png")),
            all(file.exists(full)), file.exists(trim),
            magick::image_info(magick::image_read(full[1L]))$width == 400,
            magick::image_info(magick::image_read(trim))$width == 200)
  die <- try(thorutils::pdf_to_png(pdf, 3, "invalid", output_dir = output),
             silent = TRUE)
  stopifnot(inherits(die, "try-error"), !file.exists(file.path(output, "invalid.png")))
  unlink(output, recursive = TRUE)
}
