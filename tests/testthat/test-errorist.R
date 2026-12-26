test_that("enable_errorist() and disable_errorist() handle both shims", {
  withr::local_options(error = NULL)
  local_errorist()

  expect_message(enable_errorist(), "will automatically trigger a web search")
  expect_true(is.call(getOption("error")))
  expect_true("ErroristWarningHandler" %in% getTaskCallbackNames())

  expect_message(disable_errorist(), "no longer automatically searched")
  expect_null(getOption("error"))
  expect_false("ErroristWarningHandler" %in% getTaskCallbackNames())
})

test_that("enable_errorist() changes nothing if one of the functions is invalid", {
  withr::local_options(error = NULL)
  local_errorist()

  expect_error(enable_errorist("google", "altavista"), "altavista")
  expect_error(enable_errorist("altavista", "google"), "altavista")
  expect_null(getOption("error"))
  expect_false("ErroristWarningHandler" %in% getTaskCallbackNames())
})

test_that("errors and warnings each use their own option", {
  skip_on_cran()

  output <- run_script(
    "options(errorist.error = print_error, errorist.warning = print_warning)",
    "enable_errorist()",
    "warning('A warning')",
    "stop('An error')"
  )
  expect_identical(
    searched(output),
    c("WARNING> Warning message: A warning", "ERROR> Error: An error")
  )
})

# When the package is attached ----

test_that("errorist starts by itself in an interactive session only", {
  withr::local_options(error = NULL, errorist.autoload = NULL)
  local_errorist()

  expect_message(autoload_errorist(is_interactive = FALSE), "enable_errorist()", fixed = TRUE)
  expect_null(getOption("error"))

  expect_message(autoload_errorist(is_interactive = TRUE), "will automatically trigger")
  expect_true(is.call(getOption("error")))
})

test_that("the `errorist.autoload` option turns off the start", {
  withr::local_options(error = NULL, errorist.autoload = FALSE)
  local_errorist()

  expect_silent(autoload_errorist(is_interactive = TRUE))
  expect_null(getOption("error"))

  withr::local_options(errorist.autoload = "no")
  expect_message(autoload_errorist(is_interactive = TRUE), "`errorist.autoload` option must be `TRUE` or `FALSE`")
  expect_null(getOption("error"))
})

test_that("a script that attaches errorist still stops at an error", {
  skip_on_cran()

  output <- run_script("stop('toad overboard')", "cat('Still running')")
  expect_false(any(grepl("Still running", output, fixed = TRUE)))
  expect_identical(exit_status(output), 1L)
})

test_that("detaching errorist removes both shims", {
  skip_on_cran()

  for (detach in c("detach('package:errorist')", "detach('package:errorist', unload = TRUE)")) {
    output <- run_script(
      "options(error = quote(my_handler()))",
      "enable_errorist(print_error, print_warning)",
      detach,
      "print(getOption('error'))",
      "cat('Callbacks:', getTaskCallbackNames(), '\\n')"
    )
    expect_match(output, "^my_handler\\(\\)$", all = FALSE)
    expect_match(output, "^Callbacks: *$", all = FALSE)
    expect_length(grep("no longer automatically searched", output), 1L)
  }
})

test_that("unloading errorist removes both shims, even if it is not attached", {
  skip_on_cran()

  output <- run_script(
    "options(error = quote(my_handler()))",
    "detach('package:errorist')",
    "errorist::enable_errorist(print_error, print_warning)",
    "unloadNamespace('errorist')",
    "print(getOption('error'))",
    "cat('Callbacks:', getTaskCallbackNames(), '\\n')"
  )
  expect_match(output, "^my_handler\\(\\)$", all = FALSE)
  expect_match(output, "^Callbacks: *$", all = FALSE)
})
