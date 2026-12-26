

<!-- README.md is generated from README.qmd. Please edit that file -->

# errorist <a href="https://r-pkg.thecoatlessprofessor.com/errorist/"><picture><source media="(prefers-color-scheme: dark)" srcset="man/figures/errorist-animated-logo-dark.svg"><img class="sr-logo" src="man/figures/errorist-animated-logo.svg" width="150" align="right" alt="Logo: a magnifying glass on a hexagon, with a red stop sign as its lens and the word errorist on the sign"/></picture></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/coatless-rpkg/errorist/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/coatless-rpkg/errorist/actions/workflows/R-CMD-check.yaml)
[![CRAN_Status_Badge](https://www.r-pkg.org/badges/version/errorist)](https://cran.r-project.org/package=errorist)
[![CRAN RStudio mirror
downloads](https://cranlogs.r-pkg.org/badges/errorist)](https://www.r-pkg.org/pkg/errorist)
<!-- badges: end -->

> *errorist*: one who holds to and propagates error
>
> — [Merriam
> Webster](https://www.merriam-webster.com/dictionary/errorist)

The goal of `errorist` is to automatically search errors and warnings
the second they arise.

<picture><source media="(prefers-color-scheme: dark)" srcset="man/figures/hero-dark.svg"><img class="sr-hero" src="man/figures/hero-light.svg" alt="After library(errorist), an error in the R console opens a web browser with the search results for that error, without a call to a search function." width="100%"/></picture>

## Installation

Install the released version from
[CRAN](https://CRAN.R-project.org/package=errorist):

``` r
install.packages("errorist")
```

Or install the development version from
[GitHub](https://github.com/coatless-rpkg/errorist):

``` r
# install.packages("remotes")
remotes::install_github("coatless-rpkg/errorist")
```

## Usage

``` r
library(errorist)
```

In an interactive session, this is all you need. Each error and each new
warning now opens a tab in your web browser with a search on Google.

![Recording of an R session that uses
errorist](https://media.giphy.com/media/l1IBjB9qJ2jOnntOU/giphy.gif)

To stop the search, detach the package or call `disable_errorist()`. In
a script, you have to start it with `enable_errorist()`.

To search somewhere else, pass a function of the
[searcher](https://github.com/coatless-rpkg/searcher) package or the
name of a site:

``` r
enable_errorist("stackoverflow")
enable_errorist(error_search_func = searcher::ask_claude)
```

See `vignette("working-with-errorist", package = "errorist")` for more.

## Options

If you use `errorist` often, put your settings into the file
`.Rprofile`, which `file.edit("~/.Rprofile")` opens:

``` r
options(
  errorist.error = "stackoverflow",
  errorist.warning = "google"
)

if (interactive()) {
  suppressMessages(require(errorist))
}
```

- `errorist.error`: Where to search errors. This is a search function or
  the name of a site. Defaults to `searcher::search_google`.
- `errorist.warning`: Where to search warnings, in the same form.
- `errorist.autoload`: Whether to start when the package is attached.
  Defaults to `TRUE`.
- `errorist.max_searches`: How many warnings to search at most for each
  call. Defaults to `3`.

## Motivation

The idea for `errorist` came from a conversation among [Dirk
Eddelbuettel](https://dirk.eddelbuettel.com), [Barry
Rowlingson](http://barry.rowlingson.com), and myself musing about having
compilers provide a link explaining what the error meant and how to
solve it. This conversation was sprouted due to the mouse overtext of
[XKCD Comic 1185: Ineffective Sorts](https://xkcd.com/1185/).

> StackSort connects to StackOverflow, searches for ‘sort a list’, and
> downloads and runs code snippets until the list is sorted.

This type of code search was implemented by:

<https://gkoberger.github.io/stacksort/>

The idea morphed from evaluating random code chunks to providing search
support for errors that occurred at runtime.

## Special Thanks

- [Dirk Eddelbuettel](https://dirk.eddelbuettel.com) for starting the
  discussion on [XKCD Comic 1185: Ineffective
  Sorts](https://xkcd.com/1185/).
- [Barry Rowlingson](http://barry.rowlingson.com) for the package name
  and remarks about functionality.
- [Brodie Gaslam](https://www.brodieg.com/) for pointing out
  [`addTaskCallback()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/taskCallback.html)
  as a way to create a warning handler and for a brief discussion on
  “call” objects.
- [Joshua Ulrich](https://github.com/joshuaulrich/) for advice on
  incorporating the semi-documented
  [`last.warning`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/warning.html)
  object that *R* populates with warning messages.

## License

GPL (\>= 2)
