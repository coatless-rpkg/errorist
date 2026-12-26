#' @section Options:
#'
#' Set these with [options()] before you attach the package, for instance in your
#' `.Rprofile`.
#'
#' - `errorist.error`: Where to search errors. This is a search function, such as
#'   [searcher::search_google()], or the name of a site, such as `"google"`. Defaults
#'   to Google.
#' - `errorist.warning`: Where to search warnings, in the same form.
#' - `errorist.autoload`: Whether to start searching as soon as the package is
#'   attached in an interactive session. Defaults to `TRUE`.
#' - `errorist.max_searches`: How many warnings to search at most for each call.
#'   Defaults to `3`.
#'
#' The options of [searcher::searcher-package] apply as well, for instance
#' `searcher.launch_delay`.
#'
#' @keywords internal
"_PACKAGE"
