tex <- function(fmt, ...) {
  d <- tempfile(); dir.create(d); f <- file.path(d, "a.Rmd")
  writeLines(c("---", "title: T", paste0("output: sobre::", fmt), ..., "---", "", "# S", "", "## F", "", "Text"), f)
  out <- rmarkdown::render(f, output_options = list(keep_tex = TRUE), quiet = TRUE)
  expect_gt(file.size(out), 0)
  paste(readLines(sub("pdf$", "tex", out)), collapse = "\n")
}
has <- function(x, p) expect_true(grepl(p, x, fixed = TRUE))
hasnt <- function(x, p) expect_false(grepl(p, x, fixed = TRUE))

test_that("colours accept codes and names", {
  expect_equal(sobre:::hex("#185FAF"), "185FAF")
  expect_equal(sobre:::hex("185FAF"), "185FAF")
  expect_equal(sobre:::hex("red"), "FF0000")
})

test_that("the header overrides the defaults, false removes", {
  v <- sobre:::vars(sobre:::SLIDES, list(title = "x", blue = "black", footline = FALSE))
  expect_true(all(c("blue=000000", "green=009900", "outline=true") %in% v))
  expect_false(any(grepl("^(footline|title|logo)=", v)))
  expect_true(any(grepl("logo=.*cm6ri.png$", sobre:::vars(sobre:::REPORT, list(logo = "cm6ri")))))
  expect_true("logo=my_logo.png" %in% sobre:::vars(sobre:::REPORT, list(logo = "my_logo.png")))
})

test_that("slides follow the header", {
  skip_on_cran()
  a <- tex("slides"); b <- tex("slides", "maincolor: black", "outline: false", "footline: false", "shorttitle: R & D")
  has(a, "{cmain}{HTML}{185FAF}"); has(a, "\\AtBeginSection"); has(a, "\\usefonttheme{serif}")
  has(b, "{cmain}{HTML}{000000}"); hasnt(b, "\\AtBeginSection"); has(b, "\\setbeamertemplate{footline}{}")
  has(tex("slides", "shorttitle: R & D"), "R \\& D")
})

test_that("reports follow the header", {
  skip_on_cran()
  a <- tex("report"); b <- tex("report", "margins: 3cm", "linenumbers: true", "watermark: DRAFT", "footer: V1")
  has(a, "margin=2.5cm"); hasnt(a, "\\linenumbers"); has(a, "{scrartcl}")
  has(b, "margin=3cm"); has(b, "\\linenumbers"); has(b, "DRAFT"); has(b, "\\ifoot*{V1}")
})
