test_that("the error shim is set and removed", {
  withr::local_options(error = NULL)
  local_errorist()

  enable_error_shim()
  expect_true(is.call(getOption("error")))

  disable_error_shim()
  expect_null(getOption("error"))
})

test_that("removing the error shim restores the earlier handler", {
  withr::local_options(error = expression(my_handler()))
  local_errorist()

  enable_error_shim()
  # Enabling it again must not mistake the shim for the earlier handler
  enable_error_shim()
  expect_false(identical(getOption("error"), expression(my_handler())))

  disable_error_shim()
  expect_identical(getOption("error"), expression(my_handler()))
})

test_that("removing the error shim leaves all other options alone", {
  withr::local_options(error = expression(my_handler()), digits = 7)
  local_errorist()

  enable_error_shim()
  options(digits = 3)
  disable_error_shim()

  expect_identical(getOption("digits"), 3L)
})

test_that("removing the error shim leaves a handler alone that was set since", {
  withr::local_options(error = NULL)
  local_errorist()

  enable_error_shim()
  options(error = quote(newer_handler()))
  disable_error_shim()

  expect_identical(getOption("error"), quote(newer_handler()))
})

test_that("a search function can be given by the name of a site", {
  withr::local_options(error = NULL)
  local_errorist()

  expect_no_error(enable_error_shim("bing"))
  expect_no_error(enable_warning_shim("bing"))
  expect_error(enable_error_shim("altavista"))
})

test_that("anything else than a search function is an error", {
  withr::local_options(error = NULL)
  local_errorist()

  expect_error(enable_error_shim(1), "`error_search_func` must be a function", fixed = TRUE)
  expect_error(enable_warning_shim(1), "`warning_search_func` must be a function", fixed = TRUE)
  expect_null(getOption("error"))
  expect_false("ErroristWarningHandler" %in% getTaskCallbackNames())
})

# In a script ----

test_that("an error is searched", {
  skip_on_cran()

  output <- run_script(
    "enable_error_shim(print_error)",
    "stop('toad overboard')"
  )
  expect_identical(searched(output), "ERROR> Error: toad overboard")
})

test_that("an error still stops a script", {
  skip_on_cran()

  output <- run_script(
    "enable_error_shim(print_error)",
    "stop('toad overboard')",
    "cat('Still running')"
  )
  expect_false(any(grepl("Still running", output, fixed = TRUE)))
  expect_identical(exit_status(output), 1L)
})

test_that("a search that fails is reported and still stops the script", {
  skip_on_cran()

  output <- run_script(
    "enable_error_shim(function() stop('no internet'))",
    "stop('toad overboard')",
    "cat('Still running')"
  )
  expect_match(output, "could not search.*no internet", all = FALSE)
  expect_false(any(grepl("Still running", output, fixed = TRUE)))
  expect_identical(exit_status(output), 1L)
})

test_that("errors are searched on Google by default", {
  skip_on_cran()

  output <- run_script(
    "enable_errorist()",
    "f <- function() stop('toad overboard')",
    "f()"
  )
  expect_match(
    output,
    "https://www.google.com/search?q=Error%20in%20f%28%29%20%3A%20toad%20overboard",
    fixed = TRUE, all = FALSE
  )
})
