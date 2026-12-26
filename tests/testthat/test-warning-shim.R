# What `warnings()` returns, with the calls as values and the messages as names
fake_warnings <- function(messages = character(), calls = vector("list", length(messages))) {
  structure(calls, names = messages, class = "warnings")
}

test_that("the warning shim is set and removed", {
  local_errorist()

  enable_warning_shim()
  expect_true("ErroristWarningHandler" %in% getTaskCallbackNames())

  # There is only one, also after enabling it again
  enable_warning_shim()
  expect_identical(sum(getTaskCallbackNames() == "ErroristWarningHandler"), 1L)

  disable_warning_shim()
  expect_false("ErroristWarningHandler" %in% getTaskCallbackNames())
})

# R only keeps warnings for a later search when `warn` is 0 ----

test_that("the warning shim makes R keep warnings that it prints right away", {
  withr::local_options(warn = 1)
  local_errorist()

  enable_warning_shim()
  expect_equal(getOption("warn"), 0)

  disable_warning_shim()
  expect_equal(getOption("warn"), 1)
})

test_that("the warning shim respects other values of `warn`", {
  local_errorist()

  # Warnings are errors
  withr::local_options(warn = 2)
  enable_warning_shim()
  expect_equal(getOption("warn"), 2)
  disable_warning_shim()
  expect_equal(getOption("warn"), 2)

  # Warnings are ignored
  withr::local_options(warn = -1)
  enable_warning_shim()
  expect_equal(getOption("warn"), -1)
  disable_warning_shim()
  expect_equal(getOption("warn"), -1)
})

test_that("removing the warning shim keeps a `warn` that was set since", {
  withr::local_options(warn = 1)
  local_errorist()

  enable_warning_shim()
  options(warn = 2)
  disable_warning_shim()
  expect_equal(getOption("warn"), 2)
})

# Queries ----

test_that("warning_queries() returns one line for each warning", {
  expect_identical(
    warning_queries(fake_warnings(
      c("First\n  warning", "Second warning"),
      list(quote(f(x)), NULL)
    )),
    c("Warning message: In f(x) : First warning", "Warning message: Second warning")
  )
})

test_that("warning_queries() removes the bullets of cli and the tidyverse", {
  expect_identical(
    warning_queries(fake_warnings("Column is missing.\n\u2139 Check the names.\n! 3 * 4")),
    "Warning message: Column is missing. Check the names. 3 * 4"
  )
})

test_that("warning_queries() shortens a long call", {
  long_call <- as.call(c(quote(f), as.list(1:1000)))
  query <- warning_queries(fake_warnings("A warning", list(long_call)))

  expect_match(query, "^Warning message: In f\\(1L, 2L, .* : A warning$")
  expect_lt(nchar(query), 120)
})

test_that("warning_queries() starts with the words that R uses in this language", {
  suppressWarnings(withr::local_language("de"))
  title <- ngettext(1L, "Warning message:", "Warning messages:", domain = "R")
  skip_if(title == "Warning message:", "R has no German messages here")

  expect_identical(warning_queries(fake_warnings("A warning")), paste(title, "A warning"))
})

test_that("warning_queries() copes with text that is not valid", {
  skip_if_not(l10n_info()$`UTF-8`, "\"\\xe9\" is only invalid in a UTF-8 session")

  expect_identical(
    warning_queries(fake_warnings("Cannot read caf\xe9")),
    "Warning message: Cannot read caf<e9>"
  )
})

test_that("warning_queries() is empty without warnings", {
  expect_identical(warning_queries(NULL), character())
  expect_identical(warning_queries(fake_warnings()), character())
})

# In a script ----

test_that("each distinct warning of a call is searched once", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(print_warning)",
    "f <- function() {",
    "  warning('First warning')",
    "  warning('Second warning')",
    "  warning('Random warning')",
    "  warning('Random warning')",
    "}",
    "f()"
  )
  expect_identical(
    searched(output),
    paste("WARNING> Warning message: In f() :", c("First warning", "Second warning", "Random warning"))
  )
})

test_that("only new warnings are searched", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(print_warning)",
    "warning('First warning')",
    "x <- 1",
    "warning('Second warning')",
    "warning('First warning')"
  )
  expect_identical(
    searched(output),
    c("WARNING> Warning message: First warning", "WARNING> Warning message: Second warning")
  )
})

test_that("warnings from before the warning shim are not searched", {
  skip_on_cran()

  output <- run_script(
    "warning('Old warning')",
    "x <- 1",
    "enable_warning_shim(print_warning)",
    "x <- 2",
    "warning('New warning')"
  )
  expect_identical(searched(output), "WARNING> Warning message: New warning")
})

test_that("a warning from before the warning shim is searched if it occurs again", {
  skip_on_cran()

  # R still has the old warning after `x <- 1`, but not after the new warning
  output <- run_script(
    "warning('Old warning')",
    "enable_warning_shim(print_warning)",
    "x <- 1",
    "warning('New warning')",
    "warning('Old warning')"
  )
  expect_identical(
    searched(output),
    c("WARNING> Warning message: New warning", "WARNING> Warning message: Old warning")
  )
})

test_that("a warning about attaching errorist is not searched", {
  skip_on_cran()

  # `library()` gives this warning if a newer version of R built the package
  output <- run_script(
    "attach_errorist <- function() {",
    "  warning('package ', sQuote('errorist'), ' was built under R version 9.9.9', call. = FALSE)",
    "  enable_warning_shim(print_warning)",
    "}",
    "attach_errorist()",
    "warning('cannot open file /home/errorist/data.csv')"
  )
  expect_identical(
    searched(output),
    "WARNING> Warning message: cannot open file /home/errorist/data.csv"
  )
})

test_that("a warning with text that is not valid does not end the search", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(print_warning)",
    "warning('Cannot read caf\\xe9')",
    "warning('Next warning')"
  )
  # R itself prints the invalid text as it is, so only look at the searches
  queries <- grep("^WARNING>", output, value = TRUE, useBytes = TRUE)
  expect_length(queries, 2L)
  expect_match(queries, "Cannot read caf", all = FALSE)
  expect_match(queries, "Next warning", all = FALSE)
})

test_that("warnings are searched if the same call enables the search", {
  skip_on_cran()

  # Like `source()` for a file that starts with `library(errorist)`
  output <- run_script(
    "analysis <- function() {",
    "  enable_warning_shim(print_warning)",
    "  warning('New warning', call. = FALSE)",
    "}",
    "analysis()"
  )
  expect_identical(searched(output), "WARNING> Warning message: New warning")
})

test_that("warnings from the first call are searched if the shim is set at startup", {
  skip_on_cran()

  # R does not run task callbacks at the end of an .Rprofile
  profile <- withr::local_tempfile(lines = c(
    "options(errorist.autoload = FALSE)",
    "print_warning <- function(query) cat('WARNING>', query, '\\n')",
    if (file.exists(file.path(getNamespaceInfo("errorist", "path"), "Meta", "package.rds"))) {
      "errorist::enable_warning_shim(print_warning)"
    } else {
      sprintf(
        "pkgload::load_all(%s, quiet = TRUE); enable_warning_shim(print_warning)",
        encodeString(getNamespaceInfo("errorist", "path"), quote = "\"")
      )
    }
  ))
  withr::local_envvar(
    R_PROFILE_USER = profile,
    R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep),
    R_TESTS = ""
  )
  output <- suppressWarnings(system2(
    file.path(R.home("bin"), "Rscript"),
    c("-e", shQuote("warning('First call')")),
    stdout = TRUE, stderr = TRUE
  ))
  expect_identical(searched(output), "WARNING> Warning message: First call")
})

test_that("the number of searches for one call is limited", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(print_warning)",
    "for (i in 1:10) warning('Warning ', i)"
  )
  expect_identical(searched(output), paste("WARNING> Warning message:", paste("Warning", 1:3)))
  expect_match(output, "7 more warnings", all = FALSE)

  output <- run_script(
    "options(errorist.max_searches = 5)",
    "enable_warning_shim(print_warning)",
    "for (i in 1:5) warning('Warning ', i)"
  )
  expect_length(searched(output), 5)
  expect_no_match(output, "more warning")

  output <- run_script(
    "options(errorist.max_searches = 1.5)",
    "enable_warning_shim(print_warning)",
    "for (i in 1:3) warning('Warning ', i)"
  )
  expect_length(searched(output), 1L)
  expect_match(output, "^2 more warnings", all = FALSE)

  # A limit that makes no sense is ignored
  for (limit in c("'many'", "-1")) {
    output <- run_script(
      sprintf("options(errorist.max_searches = %s)", limit),
      "enable_warning_shim(print_warning)",
      "for (i in 1:5) warning('Warning ', i)",
      "warning('Another warning')"
    )
    expect_identical(
      searched(output),
      paste("WARNING> Warning message:", c(paste("Warning", 1:3), "Another warning"))
    )
  }
})

test_that("warnings from the search function are neither shown nor searched", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(function(query) {",
    "  print_warning(query)",
    "  warning('slow internet')",
    "})",
    "warning('First warning')",
    "x <- 1"
  )
  expect_identical(searched(output), "WARNING> Warning message: First warning")
  expect_no_match(output, "slow internet")
})

test_that("a search that fails is reported and does not stop the next search", {
  skip_on_cran()

  output <- run_script(
    "enable_warning_shim(function(query) {",
    "  if (grepl('First', query)) stop('no internet')",
    "  print_warning(query)",
    "})",
    "warning('First warning')",
    "warning('Second warning')"
  )
  expect_match(output, "could not search.*no internet", all = FALSE)
  expect_identical(searched(output), "WARNING> Warning message: Second warning")
})
