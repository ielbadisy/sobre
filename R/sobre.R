# Defaults of the YAML variables; those without a default are read by the style files in inst/tex
COLORS <- list(maincolor = "185FAF", blue = "185FAF", green = "009900", red = "CC0000")
SLIDES <- c(COLORS, list(titlecolor = "1F6B3F", fonttheme = "serif", aspectratio = 169, fontsize = "11pt",
  logoheight = "1.2cm", footer = TRUE, outline = TRUE))
REPORT <- c(COLORS, list(titlecolor = "1F1F1F", documentclass = "scrartcl", papersize = "a4", fontsize = "11pt",
  margin = "2.5cm", logoheight = "1.2cm", colorlinks = TRUE, linkcolor = "cmain",
  citecolor = "cmain", urlcolor = "cmain"))
CHUNK <- list(echo = FALSE, warning = FALSE, message = FALSE, comment = "", fig.align = "center")

hex <- function(x) {
  x <- sub("^([0-9A-Fa-f]{6})$", "#\\1", x)
  sub("#", "", grDevices::rgb(t(grDevices::col2rgb(x)), maxColorValue = 255))
}
logo <- function(x) {
  f <- system.file("logos", paste0(x, ".png"), package = "sobre")
  if (nzchar(f)) f else x
}
vars <- function(def, meta) {
  v <- utils::modifyList(def, meta[intersect(names(meta), c(names(def), "logo"))])
  col <- intersect(names(v), c(names(COLORS), "titlecolor"))
  v[col] <- lapply(v[col], hex)
  if (length(v[["logo"]])) v$logo <- logo(v[["logo"]]) # [[ ]]: $ would match logoheight
  v <- Filter(function(x) !isFALSE(x), v)
  v[vapply(v, isTRUE, NA)] <- "true"
  v$graphics <- "true" # pandoc then keeps the figures inside the text width
  rbind("--variable", paste0(names(v), "=", unlist(v))) |> c()
}

# The style is a pandoc template, filled with the variables and included first in the preamble, so pandoc's own
# LaTeX template is used as is and the user's includes can override everything
style <- function(fmt, name, def) {
  tex <- tempfile(name, fileext = ".tex"); pre <- fmt$pre_processor
  fmt$pandoc$args <- c("--include-in-header", tex, fmt$pandoc$args)
  fmt$knitr$opts_chunk <- utils::modifyList(as.list(fmt$knitr$opts_chunk), CHUNK)
  fmt$pre_processor <- function(metadata, input_file, ...) {
    v <- vars(def, metadata)
    tpl <- system.file("tex", paste0(name, ".tex"), package = "sobre")
    rmarkdown::pandoc_convert(normalizePath(input_file), "latex", output = tex,
      options = c("--wrap=none", "--template", tpl, v))
    csl <- if (is.null(metadata[["csl"]])) c("--csl", system.file("csl/vancouver.csl", package = "sobre"))
    c(pre(metadata, input_file, ...), v, csl)
  }
  fmt
}

#' Academic slides
#'
#' Beamer slides with a serif font, an outline before each section, a footer and coloured maths.
#' Start from the example: `rmarkdown::draft("talk", "slides", package = "sobre")`.
#'
#' @param slide_level Heading level that starts a slide.
#' @param fig_width,fig_height Default size of the figures, in inches.
#' @param latex_engine,dev LaTeX engine and graphics device.
#' @param ... Other arguments of [rmarkdown::beamer_presentation()].
#'
#' @section Variables of the YAML header:
#' All are optional and go at the top level of the header, next to `title`. Colours are R colour names or
#' quoted hexadecimal codes (`"#185FAF"`).
#' \describe{
#'   \item{`maincolor`}{Title of the talk, bullets, current section (`"#185FAF"`).}
#'   \item{`titlecolor`}{Slide titles and key messages (`"#1F6B3F"`).}
#'   \item{`blue`, `green`, `red`}{Colours of `\blue{}`, `\green{}`, `\red{}`, blocks and diagrams.}
#'   \item{`fonttheme`}{`serif`, or `default` for sans serif.}
#'   \item{`fontsize`, `aspectratio`}{`11pt` and `169`.}
#'   \item{`logo`, `logoheight`}{Image on the title page: a file, `cm6ri` or `um6ss`; height `1.2cm`.}
#'   \item{`shorttitle`}{Title in the footer (the title).}
#'   \item{`footer`, `outline`}{`false` to remove the footer or the outline slides.}
#'   \item{`outlinetitle`}{Title of the outline slides (`Outline`, or `Plan` with `lang: fr`).}
#'   \item{`csl`}{Citation style (Vancouver).}
#' }
#' @return An R Markdown output format.
#' @export
#' @examples
#' slides(toc = FALSE)$pandoc$to
slides <- function(slide_level = 2, fig_width = 8, fig_height = 3.7, latex_engine = "lualatex",
                   dev = "cairo_pdf", ...) {
  fmt <- rmarkdown::beamer_presentation(slide_level = slide_level, fig_width = fig_width, fig_height = fig_height,
    latex_engine = latex_engine, dev = dev, ...)
  fmt$pandoc$args <- c("--metadata", "section-titles=false", fmt$pandoc$args)
  style(fmt, "slides", SLIDES)
}

#' Academic PDF document
#'
#' A4 document with numbered sections, the same colours, coloured maths and diagrams as [slides()].
#' Start from the example: `rmarkdown::draft("report", "report", package = "sobre")`.
#'
#' @param number_sections Number the sections?
#' @param ... Other arguments of [rmarkdown::pdf_document()], such as `toc`.
#' @inheritParams slides
#'
#' @section Variables of the YAML header:
#' All are optional and go at the top level of the header, next to `title`. Colours are R colour names or
#' quoted hexadecimal codes (`"#185FAF"`).
#' \describe{
#'   \item{`maincolor`}{Links (`"#185FAF"`).}
#'   \item{`titlecolor`}{Title and headings (`"#1F1F1F"`).}
#'   \item{`blue`, `green`, `red`}{Colours of `\blue{}`, `\green{}`, `\red{}` and diagrams.}
#'   \item{`fontsize`, `papersize`, `margin`}{`11pt`, `a4`, `2.5cm`.}
#'   \item{`documentclass`}{A KOMA-Script class: `scrartcl`, or `scrreprt` for chapters.}
#'   \item{`logo`, `logoheight`}{Image above the title: a file, `cm6ri` or `um6ss`; height `1.2cm`.}
#'   \item{`institute`}{Affiliation under the date.}
#'   \item{`shorttitle`}{Running title at the top of the pages after the first.}
#'   \item{`footer`}{Text at the bottom left of every page.}
#'   \item{`linenumbers`}{`true` for numbered lines.}
#'   \item{`watermark`}{Large pale text across the pages, such as `DRAFT`.}
#'   \item{`csl`}{Citation style (Vancouver).}
#' }
#' @return An R Markdown output format.
#' @export
#' @examples
#' report(toc = TRUE)$pandoc$to
report <- function(number_sections = TRUE, fig_width = 6.5, fig_height = 3.6, latex_engine = "lualatex",
                   dev = "cairo_pdf", ...) {
  rmarkdown::pdf_document(number_sections = number_sections, fig_width = fig_width, fig_height = fig_height,
    latex_engine = latex_engine, dev = dev, ...) |> style("report", REPORT)
}
