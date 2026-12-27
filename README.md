
# sobre

Sober academic slides and PDF documents for Quarto and R Markdown. The
text is yours, the look is set by a few variables in the YAML header.

## Installation

``` r
remotes::install_github("ielbadisy/sobre")
```

LuaLaTeX is needed (`tinytex::install_tinytex()` or TeX Live).

## Start

With Quarto (1.8 or later):

``` r
sobre::newqmd("talk", "slides")        # talk/talk.qmd
sobre::newqmd("report", "report")      # report/report.qmd
sobre::newqmd("mybook", "book")        # mybook/_quarto.yml and chapters/, Quarto only
```

then `quarto render talk/talk.qmd`, or the Render button. The style is
copied next to the file, in `_extensions/`: run the same line again to
update it, the text is kept.

With R Markdown:

``` r
rmarkdown::draft("talk", "slides", package = "sobre", edit = FALSE)     # talk/talk.Rmd
rmarkdown::render("talk/talk.Rmd")
```

In RStudio: New File, R Markdown, From Template. All the examples render
as they are and list every variable in the header.

## Slides

``` yaml
title: "Title of the talk"
format: sobre-beamer             # R Markdown: output: sobre::slides
shorttitle: "Short title"
logo: logo.png
maincolor: "#185FAF"
titlecolor: "#1F6B3F"
```

![](man/figures/slides.png)

## Document

``` yaml
title: "Title of the document"
format:                          # R Markdown: output: sobre::report:
  sobre-pdf:
    toc: true
margins: 2.5cm
linenumbers: true
watermark: DRAFT
```

![](man/figures/report.png)

## Book

`quarto render mybook` gives `mybook/_book/*.pdf` and `mybook/*.tex`,
the LaTeX file the PDF was compiled from. That file is short and
readable: `\chapter`, `\label`, `\ref`, `\citep`, `tabular`, TikZ code,
and one environment per kind of content, without the code Quarto usually
adds.

| In the `.qmd`                                                  | In the `.tex`                                 |
|:---------------------------------------------------------------|:----------------------------------------------|
| R chunk, its result                                            | `rcode`, `routput`                            |
| `::: {.callout-note title="..."}`, `-tip`, `-warning`          | `note`, `tip`, `warning`: a bold run-in title |
| `::: {#fig-name}` with a `{=latex}` block                      | `figure` with the TikZ diagram                |
| `::: {#alg-name}`, `{#def-name}`, `{#thm-name}`                | `algo`, `definition`, `theorem`               |
| `@fig-name`, `@tbl-name`, `@eq-name`, `@sec-name`, `@alg-name` | `Figure~\ref{fig-name}`, …                    |

The chapters, the page size and the colours are set in `_quarto.yml`;
`fullwidth: true` runs the text almost to the edges.
`chapters/template.qmd` is the plan of a chapter, to copy.

## Variables

| Variable        | `slides` default | `report` default |
|:----------------|:-----------------|:-----------------|
| `maincolor`     | 185FAF           | 185FAF           |
| `blue`          | 185FAF           | 185FAF           |
| `green`         | 009900           | 009900           |
| `red`           | CC0000           | CC0000           |
| `titlecolor`    | 1F6B3F           | 1F1F1F           |
| `fonttheme`     | serif            |                  |
| `aspectratio`   | 169              |                  |
| `fontsize`      | 11pt             | 11pt             |
| `logoheight`    | 1.2cm            | 1.2cm            |
| `footline`      | true             |                  |
| `outline`       | true             |                  |
| `documentclass` |                  | scrartcl         |
| `papersize`     |                  | a4               |
| `margins`       |                  | 2.5cm            |

Without a default: `logo`, `shorttitle`, `csl` (both); `outlinetitle`
(slides); `institute`, `footer`, `linenumbers`, `watermark` (report).
See `?sobre::slides` and `?sobre::report`. Colours are quoted
hexadecimal codes; R Markdown also accepts R colour names.

## In the text

- `\blue{}`, `\green{}`, `\red{}`: coloured words and maths, one colour
  per symbol
- `\takeaway{}`: key message of a slide; `\backup`: the slides after it
  are not counted
- `### Title`, `### Title {.alert}`, `### Title {.example}`: blue, red
  and green blocks
- `box`, `hot`, `good`, `bad`, `num`, `lab`, `arr`, `back`: styles for
  TikZ diagrams, in both formats

The Vancouver citation style is distributed under CC BY-SA 3.0. The
logos in `inst/logos` belong to their institutions.
