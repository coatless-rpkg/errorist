# Run lines of code as a script of its own, with errorist attached, and return
# what it prints. Errors and warnings that reach the top level cannot be tested in
# this session, since testthat catches them.
run_script <- function(...) {
  path <- getNamespaceInfo("errorist", "path")
  attach_errorist <- if (file.exists(file.path(path, "Meta", "package.rds"))) {
    sprintf("library(errorist, lib.loc = %s)", encodeString(dirname(path), quote = "\""))
  } else {
    sprintf("pkgload::load_all(%s, quiet = TRUE)", encodeString(path, quote = "\""))
  }

  script <- withr::local_tempfile(fileext = ".R")
  writeLines(
    c(
      attach_errorist,
      # Search functions that only print, one for each kind of condition
      "print_error <- function(query = geterrmessage()) cat('ERROR>', query)",
      "print_warning <- function(query) cat('WARNING>', query, '\\n')",
      ...
    ),
    script
  )

  withr::local_envvar(
    R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
    R_TESTS = ""
  )
  suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(script)),
    stdout = TRUE, stderr = TRUE
  ))
}

# Queries that the script searched for
searched <- function(output) {
  trimws(grep("^(ERROR|WARNING)>", output, value = TRUE))
}

exit_status <- function(output) {
  attr(output, "status") %||% 0L
}

`%||%` <- function(x, y) if (is.null(x)) y else x

# Undo everything that errorist changes at the end of a test
local_errorist <- function(env = parent.frame()) {
  withr::defer({
    disable_error_shim()
    disable_warning_shim()
  }, envir = env)
}
