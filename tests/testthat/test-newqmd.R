test_that("the Quarto defaults are those of R Markdown", {
  y <- yaml::read_yaml(system.file("quarto/_extensions/sobre/_extension.yml", package = "sobre"))$contributes$formats
  same <- function(q, r) expect_equal(lapply(q[names(r)], as.character), lapply(r, as.character))
  same(c(y$common, y$beamer), sobre:::SLIDES)
  same(c(y$common, y$pdf), sobre:::REPORT)
})

test_that("newqmd updates the style and keeps the text", {
  f <- newqmd(tempfile("talk"), "slides"); s <- file.path(dirname(f), "_extensions/sobre/slides.tex")
  writeLines("mine", f); writeLines("old", s)
  newqmd(dirname(f), "slides")
  expect_equal(readLines(f), "mine")
  expect_gt(length(readLines(s)), 50)
})

test_that("a book renders, from a clean LaTeX file", {
  skip_on_cran(); skip_if(Sys.which("quarto") == "")
  d <- dirname(newqmd(tempfile("book"), "book"))
  expect_equal(system2("quarto", c("render", shQuote(d)), stdout = FALSE, stderr = FALSE), 0)
  expect_length(list.files(file.path(d, "_book"), "pdf$"), 1)
  x <- readLines(list.files(d, "tex$", full.names = TRUE)) |> paste(collapse = "\n")
  for (p in c("\\mainmatter", "\\label{fig-idea}", "\\begin{rcode}", "\\begin{tabular}{lrrr}", "\\citep{kaplan1958}",
    "Algorithm~\\ref{alg-km}", "\\begin{note}{In this chapter}")) expect_true(grepl(p, x, fixed = TRUE), info = p)
  for (p in c("pandocbounded", "phantomsection", "hypertarget", "tightlist", "@ifpackageloaded", "SOBRECODE", "??"))
    expect_false(grepl(p, x, fixed = TRUE), info = p)
})

test_that("fullwidth widens the text", {
  skip_on_cran(); skip_if(Sys.which("quarto") == "")
  d <- dirname(newqmd(tempfile("book"), "book"))
  writeLines("# One\n\nText.", file.path(d, "index.qmd"))
  writeLines(c("project: {type: book}", "book: {title: T, author: A, chapters: [index.qmd]}", "format: sobre-book-pdf",
    "fullwidth: true"), file.path(d, "_quarto.yml"))
  expect_equal(system2("quarto", c("render", shQuote(d)), stdout = FALSE, stderr = FALSE), 0)
  x <- readLines(list.files(d, "tex$", full.names = TRUE))
  expect_true(any(grepl("inner=14mm, outer=12mm", x))); expect_false(any(grepl("inner=20mm", x)))
})

test_that("a new call keeps the chapters and does not bring back deleted ones", {
  d <- dirname(newqmd(tempfile("book"), "book"))
  writeLines("mine", file.path(d, "index.qmd")); unlink(file.path(d, "chapters/template.qmd"))
  newqmd(d, "book")
  expect_equal(readLines(file.path(d, "index.qmd")), "mine")
  expect_false(file.exists(file.path(d, "chapters/template.qmd")))
})

test_that("both Quarto formats render", {
  skip_on_cran(); skip_if(Sys.which("quarto") == "")
  for (type in c("slides", "report")) {
    f <- newqmd(tempfile(type), type)
    expect_equal(system2("quarto", c("render", shQuote(f)), stdout = FALSE, stderr = FALSE), 0)
    expect_gt(file.size(sub("qmd$", "pdf", f)), 0)
  }
})
