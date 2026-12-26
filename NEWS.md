# errorist 0.2.0

## Changes

- `library(errorist)` only starts the automatic search in an interactive session.
  Call `enable_errorist()` to use it in a script.

- At most three warnings are searched for each call, so that a loop with many
  warnings does not fill your browser with tabs. The new option
  `errorist.max_searches` changes this number.

- Each distinct warning is searched once.

- errorist requires searcher 0.1.0, which finds the message of errors from the
  tidyverse and other packages that use rlang or cli.

## Features

- All functions and options accept the name of a site instead of a search function,
  such as `enable_errorist("stackoverflow")` or `options(errorist.error = "claude")`.

## Fixes

- A call with two or more warnings no longer stops the search for warnings with
  the error `'length = 2' in coercion to 'logical(1)'` in R 4.3.0 and later.

- An error stops a script again. Before, a script that attached errorist kept
  running after an error and reported success.

- The option `errorist.error` is no longer ignored. `enable_errorist()` used
  `errorist.warning` for errors as well.

- `disable_errorist()` only restores the options that errorist changed. Before, it
  could reset all options, such as `digits` and `width`, to their values from when
  the package was attached.

- `disable_errorist()` keeps an `error` handler and a `warn` level that were set
  while errorist was active.

- errorist no longer changes the option `warn` if it is negative, or 2 or higher,
  since these values ignore warnings or turn them into errors.

- `detach("package:errorist")` ends the automatic search. Before, this needed
  `unload = TRUE`.

- Attaching errorist no longer searches a warning from before, or the warning that
  errorist was built for a newer version of R.

- The search for warnings no longer ends if a search fails, or if a warning contains
  invalid text, for instance from a file with another encoding.

- The first words of a warning, such as "Warning message:", are translated like the
  rest of the message.

## Documentation

- errorist has a logo, which comes in a light and a dark version, each static and
  animated.

- The vignette and the README use Quarto and have annotated diagrams, in a light
  and a dark version.

- The website has a new design with a dark mode and a search.

# errorist 0.1.3

## Fixes

- Fixed a link inside an Rd file that was missing the package
  ([#15](https://github.com/coatless-rpkg/errorist/issues/15))

# errorist 0.1.2

## Fixes

- Revised the warning check as empty warnings no longer have a `NULL` return.
  ([#13](https://github.com/coatless-rpkg/errorist/issues/13))

## Deployment

- Added pkgdown website
  ([#14](https://github.com/coatless-rpkg/errorist/pull/14))
- Updated to the latest version of `r-lib` GitHub actions. 
  ([#14](https://github.com/coatless-rpkg/errorist/pull/14))

# errorist 0.1.1

## Fixes

- Switched insertion shiv `message()` to `packageStartupMessage()`.
  ([#12](https://github.com/coatless-rpkg/errorist/pull/12))

- Removed `LazyData: true` from `DESCRIPTION`.
  ([#12](https://github.com/coatless-rpkg/errorist/pull/12))


- Switched URLs to using `https` instead of `http` and removed broken links.
  ([#12](https://github.com/coatless-rpkg/errorist/pull/12))

## Deployment

- Updated to the latest version of `r-lib` GitHub actions. 
  ([#12](https://github.com/coatless-rpkg/errorist/pull/12))

# errorist 0.1.0

## Feature

- When multiple warnings occur, each unique warning is searched separately
  instead of searching only the latest value. ([#9](https://github.com/coatless-rpkg/errorist/pull/9),
  closing ([#7](https://github.com/coatless-rpkg/errorist/issues/7)))

## Fixes

- Warning messages now have their locale specific prefix. 
  ([#9](https://github.com/coatless-rpkg/errorist/pull/9))

- Ensured the `last.warning` object was created by setting `options('warn' = 0)`,
  which is the default value. Upon unload, the warning level is restored to
  the old value. ([#8](https://github.com/coatless-rpkg/errorist/pull/8))
  
- Fixed a spurious URL in README/NEWS.md
  
## Documentation

- Improved the package vignette by providing examples of how the handler pick
  up errors and warnings. ([#10](https://github.com/coatless-rpkg/errorist/pull/10))


# errorist 0.0.3

## Fixes

- Address an erroneous unit test that was comparing functions within namespaces
  instead of environments.

# errorist 0.0.2

## Fixes

- Imported the `search_google` function from `searcher` to satisfy `R CMD check`.

## Test Infrastructure

- Enable the use of two cores to speed up Travis-CI builds.

# errorist 0.0.1

## Features

- Created shims for warning and error handling
- Automatically load and unload shims alongside package calls.
- Added coverage tests to verify the presence of the handlers and for 
  checking the contents of the error handler.

## Special Thanks

This package exists in large part due to conversations or assistance from
the following folks:

- [Dirk Eddelbuettel](http://dirk.eddelbuettel.com) for starting the discussion
  on [XKCD Comic 1185: Ineffective Sorts](https://xkcd.com/1185/).
- [Barry Rowlingson](http://barry.rowlingson.com) for the package name and
  remarks about functionality.
- [Brodie Gaslam](https://www.brodieg.com/) for pointing out 
  [`addTaskCallback()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/taskCallback.html)
  as a way to create a warning handler and for a brief discussion on "call"
  objects.
- [Joshua Ulrich](https://github.com/joshuaulrich/) for advise on incorporating
  the semi-documented [`last.warning`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/warning.html)
  object that _R_ populates with warning messages.
  
