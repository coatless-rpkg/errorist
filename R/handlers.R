# What errorist changed, so that it can undo it. Each entry is `NULL` unless the
# shim that made the change is enabled.
errorist_state <- new.env(parent = emptyenv())

# Name of the task callback
warning_callback <- "ErroristWarningHandler"

#' Turn the Automatic Search On or Off
#'
#' Searches for errors and warnings in a web browser when they occur.
#'
#' @param error_search_func,warning_search_func
#'   What to do with an error or a warning. This is a function that searches a
#'   site, such as [searcher::search_google()], or the name of a site, such as
#'   `"google"`. The sites are listed in [searcher::search_site()]. The defaults
#'   come from the options `errorist.error` and `errorist.warning`. Without them,
#'   both are searched on [Google](https://www.google.com/).
#'
#' @return
#' `NULL`, invisibly. The functions are called for their side effects.
#'
#' @details
#' In an interactive session, `enable_errorist()` is called when the package is
#' attached. To prevent this, set the option `errorist.autoload` to `FALSE` first.
#'
#' `disable_errorist()` is called when the package is detached. It restores the
#' settings from before.
#'
#' In a script, you have to call `enable_errorist()` yourself. The addresses to
#' search are printed then instead of opened, and an error still stops the script.
#'
#' @seealso
#' [enable_error_shim()] and [enable_warning_shim()] to search only errors or only
#' warnings.
#'
#' @export
#' @rdname errorist_init
#' @examples
#' # Search errors and warnings on Google
#' enable_errorist()
#'
#' # Some code ...
#'
#' # Stop searching
#' disable_errorist()
#'
#' # Choose where to search, with a function or with the name of a site
#' enable_errorist(
#'   error_search_func = searcher::search_bing,
#'   warning_search_func = "stackoverflow"
#' )
#'
#' # Some code ...
#'
#' disable_errorist()
enable_errorist <- function(
    error_search_func = getOption("errorist.error", searcher::search_google),
    warning_search_func = getOption("errorist.warning", searcher::search_google)) {
  # Look at both before changing anything
  error_search_func <- as_search_function(error_search_func, "error_search_func")
  warning_search_func <- as_search_function(warning_search_func, "warning_search_func")

  enable_error_shim(error_search_func)
  enable_warning_shim(warning_search_func)

  packageStartupMessage(
    "Warnings and errors will automatically trigger a web search."
  )
  invisible()
}

#' @export
#' @rdname errorist_init
disable_errorist <- function() {
  disable_error_shim()
  disable_warning_shim()

  packageStartupMessage("Warnings and errors are no longer automatically searched.")
  invisible()
}

#' Search Only Errors or Only Warnings
#'
#' Turns the automatic search on or off for errors or for warnings.
#'
#' @inheritParams enable_errorist
#' @inherit enable_errorist return
#'
#' @section Errors:
#' _R_ calls the function in the `error` option when an error reaches the top
#' level, so errors that are caught, for instance by [try()], are not searched.
#' `enable_error_shim()` sets this option. `disable_error_shim()` restores the
#' function that was there before, unless something else has changed it since.
#'
#' @section Warnings:
#' `enable_warning_shim()` adds a function that _R_ runs behind each top-level call,
#' using [addTaskCallback()]. It searches the warnings that the call left behind:
#'
#' - Each distinct warning is searched once.
#' - At most three warnings are searched for each call, so that a loop with many
#'   warnings does not fill your browser with tabs. The option
#'   `errorist.max_searches` changes this number.
#' - Warnings from before are not searched. _R_ keeps them until another call gives
#'   warnings, so if the next warnings are exactly the same, errorist cannot tell that
#'   they are new.
#' - If a call fails, its warnings are searched behind the next call that does not.
#'
#' _R_ only keeps warnings for later if the option `warn` is `0`, which is its
#' default. If it is `1`, `enable_warning_shim()` sets it to `0`, and
#' `disable_warning_shim()` sets it back. Other values are left alone, since they
#' ignore warnings or turn them into errors.
#'
#' @seealso
#' [enable_errorist()] to search both errors and warnings.
#'
#' @export
#' @rdname shims
#' @examples
#' # Search only errors
#' enable_error_shim()
#'
#' # Some code ...
#'
#' disable_error_shim()
#'
#' # Search only warnings, and do so on Stack Overflow
#' enable_warning_shim(searcher::search_stackoverflow)
#'
#' # Some code ...
#'
#' disable_warning_shim()
enable_error_shim <- function(
    error_search_func = getOption("errorist.error", searcher::search_google)) {
  search <- as_search_function(error_search_func, "error_search_func")
  disable_error_shim()

  errorist_state$old_error <- options(error = error_handler(search))
  errorist_state$new_error <- getOption("error")
  invisible()
}

#' @rdname shims
#' @export
disable_error_shim <- function() {
  # Something else may have replaced the handler since, which is not ours to undo
  if (!is.null(errorist_state$old_error) &&
      identical(getOption("error"), errorist_state$new_error)) {
    options(errorist_state$old_error)
  }

  errorist_state$old_error <- NULL
  errorist_state$new_error <- NULL
  invisible()
}

#' @rdname shims
#' @export
enable_warning_shim <- function(
    warning_search_func = getOption("errorist.warning", searcher::search_google)) {
  search <- as_search_function(warning_search_func, "warning_search_func")
  disable_warning_shim()

  if (identical(as.integer(getOption("warn")), 1L)) {
    errorist_state$old_warn <- options(warn = 0L)
  }

  addTaskCallback(warning_handler(search), name = warning_callback)
  invisible()
}

#' @rdname shims
#' @export
disable_warning_shim <- function() {
  removeTaskCallback(warning_callback)

  if (!is.null(errorist_state$old_warn) && identical(getOption("warn"), 0L)) {
    options(errorist_state$old_warn)
  }

  errorist_state$old_warn <- NULL
  invisible()
}

as_search_function <- function(search, what) {
  if (is.character(search)) {
    search <- searcher::searcher(search)
  }

  if (!is.function(search)) {
    stop(
      "`", what, "` must be a function, such as `searcher::search_google`, ",
      "or the name of a site.",
      call. = FALSE
    )
  }
  search
}

#' Create a Function for the `error` Option
#'
#' @param search Function that searches the last error if it is called without
#'               arguments.
#'
#' @noRd
error_handler <- function(search) {
  function() {
    run_search(search)

    # R does not stop a script at an error if there is a handler, so do it here. This
    # includes the few errors that R survives, such as one in a finalizer.
    if (!interactive()) {
      quit("no", status = 1L, runLast = FALSE)
    }
  }
}

#' Create a Task Callback that Searches New Warnings
#'
#' @param search Function that searches the text that it is called with.
#'
#' @return
#' A function with the arguments that [addTaskCallback()] describes. It returns
#' `TRUE`, which keeps the callback in place.
#'
#' @noRd
warning_handler <- function(search) {
  # R keeps the warnings of a call until another call gives warnings, so these are
  # from before
  old <- warning_queries()
  searched <- character()

  function(expr, value, ok, visible) {
    queries <- warning_queries()

    if (!identical(queries, old)) {
      old <<- NULL
      new <- setdiff(queries, searched)
      searched <<- c(searched, new)

      # `library(errorist)` often warns about the version of R that built errorist
      about_errorist <- grepl(sQuote("errorist"), new, fixed = TRUE)
      search_warnings(new[!about_errorist], search)
    }
    TRUE
  }
}

#' Get the Text to Search for Each Warning
#'
#' @param x Warnings, as returned by [warnings()].
#'
#' @return
#' The warnings as _R_ prints them, but each on one line and without bullets.
#'
#' @noRd
warning_queries <- function(x = warnings()) {
  if (length(x) == 0L) {
    return(character())
  }

  # Use the translations of R itself, since the message is translated as well
  title <- ngettext(1L, "Warning message:", "Warning messages:", domain = "R")
  calls <- vapply(unclass(x), function(call) {
    if (is.null(call)) {
      return("")
    }
    call <- deparse(call, width.cutoff = 60L, nlines = 1L)[[1L]]
    gettextf("In %s :", call, domain = "R")
  }, character(1))

  # Most functions of R stop at text that is not valid, such as text from a file with
  # another encoding, so write out its bytes
  messages <- iconv(enc2utf8(names(x)), "UTF-8", "UTF-8", sub = "byte")
  messages <- gsub("\n\\s*[!*\u2022\u2139\u2192\u2714\u2716]\\s+", " ", messages)
  unname(trimws(gsub("\\s+", " ", paste(title, calls, messages))))
}

search_warnings <- function(queries, search) {
  limit <- getOption("errorist.max_searches")
  if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) || limit < 0) {
    limit <- 3
  }
  limit <- floor(limit)

  for (query in queries[seq_len(min(limit, length(queries)))]) {
    run_search(search, query)
  }

  skipped <- length(queries) - limit
  if (skipped > 0) {
    message(
      skipped, ngettext(skipped, " more warning was", " more warnings were"),
      " not searched. The `errorist.max_searches` option sets the limit."
    )
  }
}

# A search that fails should not add to the problems that R is reporting
run_search <- function(search, ...) {
  tryCatch(
    suppressWarnings(search(...)),
    error = function(e) message("errorist could not search: ", conditionMessage(e))
  )
  invisible()
}
