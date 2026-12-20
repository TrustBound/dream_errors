# Contributing to Dream Errors

Dream Errors is the shared error type of the Dream packages. Other packages depend on it, so a change to the type is a change to all of them. Open an issue before you add a variant or a function, and name the package that needs it.

## Run the tests

1. Run `gleam test`.
2. Run `make coverage`. It runs the tests with `cover`, the coverage tool of Erlang, prints each line of `src` that no test runs, and fails below 100%.

Dream Errors depends on no Dream package, also not for its tests. So the tests are plain Gleam: `test/testing.gleam` is a small runner that prints each failed test with the expected and the actual value, and stops with exit status 1. The tests are black-box tests: they call only the public API. Each test has the parts Arrange, Act and Assert, makes one assertion, and compares exact values. Its name states the behavior that it protects.

## Write the docs

Every code block in the README, the guide, the doc comments and the release notes is a copy of a tested file. Dream Snippets checks each block against its file. It runs from the small project in `standards/`, so that Dream Errors itself needs no Dream package: run `make check-snippets`.

1. Put the code in a file in `test/snippets`, and add a test for it to `test/dream_errors/snippets_test.gleam`.
2. Put a heading directly above the block. End the heading with the "Tested snippet" badge, which links to the file at the release tag, for example `https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/store_error_to_error.gleam`. Add `#L4-L9` to the link for a part of a file.
3. In the README, add the guide badge after the tested snippet badge. It links to the section of the guide that shows the same code.
4. Give each fence a language.

## Before a commit

Run `make check`: the format check, the build with warnings as errors, the tests, the coverage, the docs build and the snippet check.

A commit message has the form `type(DRM-123): reason`, where the type is `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `ci` or `chore`. Add `!` after the scope for a breaking change. After a blank line come the sections `## Why This Change Was Made`, `## What Was Changed` and `## Note to Future Engineer`.
