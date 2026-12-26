autoload_errorist <- function(is_interactive = interactive()) {
  autoload <- getOption("errorist.autoload", TRUE)

  if (!identical(autoload, TRUE) && !identical(autoload, FALSE)) {
    packageStartupMessage("The `errorist.autoload` option must be `TRUE` or `FALSE`.")
  } else if (autoload && is_interactive) {
    enable_errorist()
  } else if (autoload) {
    packageStartupMessage(
      "Warnings and errors are not searched in a script.\n",
      "Call `enable_errorist()` to do so anyway."
    )
  }
}

.onAttach <- function(libname, pkgname) {
  autoload_errorist()
}

.onDetach <- function(libpath) {
  disable_errorist()
}

# The package may also be used without attaching it
.onUnload <- function(libpath) {
  disable_error_shim()
  disable_warning_shim()
}
