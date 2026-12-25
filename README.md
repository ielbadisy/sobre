
# sobre

Sober academic slides and PDF documents for R Markdown. The text is
yours, the look is set by a few variables in the YAML header.

## Installation

From the package folder:

``` r
install.packages("sobre-package", repos = NULL, type = "source")
```

LuaLaTeX is needed (`tinytex::install_tinytex()` or TeX Live).

## Start

``` r
rmarkdown::draft("talk", "slides", package = "sobre")     # talk/talk.Rmd
rmarkdown::draft("report", "report", package = "sobre")   # report/report.Rmd
```

In RStudio: New File, R Markdown, From Template. Both examples render as
they are and list every variable in the header.

## Slides

``` yaml
title: "Title of the talk"
output: sobre::slides
shorttitle: "Short title"
logo: logo.png
maincolor: "#185FAF"
titlecolor: "#1F6B3F"
```

![](man/figures/slides.png)

## Document

``` yaml
title: "Title of the document"
output:
  sobre::report:
    toc: true
margin: 2.5cm
linenumbers: true
watermark: DRAFT
```

![](man/figures/report.png)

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
| `footer`        | true             |                  |
| `outline`       | true             |                  |
| `documentclass` |                  | scrartcl         |
| `papersize`     |                  | a4               |
| `margin`        |                  | 2.5cm            |

Without a default: `logo`, `shorttitle`, `csl` (both); `outlinetitle`
(slides); `institute`, `footer`, `linenumbers`, `watermark` (report).
See `?sobre::slides` and `?sobre::report`. Colours are R colour names or
quoted hexadecimal codes.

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
