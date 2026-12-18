# Changelog

All notable changes to Dream Errors are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - Unreleased

### Changed
- **Breaking:** `NotFound` carries the package's own error as its
  `cause`, like every other variant: `NotFound(message, cause)`. Two
  kinds of absence can mean different things, for example a missing
  document and a missing search index. The cause lets code tell them
  apart without reading the message.
- **Breaking:** the functions that read a property start with `get_`,
  as in every Dream package: `message` is now `get_message`, `cause` is
  now `get_cause`, and `kind_name` is now `get_kind_name`. The old
  names are gone, with no alias.
- **Breaking:** `get_cause(error)` gives the cause itself, not an
  `Option`, because every variant now has one.
- `map_cause(error, with)` changes the cause of a `NotFound` too.
- The tests are plain Gleam tests. Dream Errors has no Dream package in
  `gleam.toml`, also not for development. `scripts/coverage.escript`
  measures the line coverage with `cover` and fails below 100%.
- Dream Snippets checks each code block of the docs. It runs from
  `standards/`, a small project of its own that is not published, so
  the package needs no Dream package. `make check` and CI run it.
- Every public function has a doc comment with a tested example.
- The examples name the mapping function after the error type, as in
  `store_error_to_error`. Two packages then never give one file two
  functions with the same name.

### Removed
- `message`, `cause` and `kind_name`. Use `get_message`, `get_cause`
  and `get_kind_name`.

### Upgrading from 1.0.0

1. Give each `NotFound` that your package builds its own error as the
   cause, as for every other variant.
2. Add the cause to each `NotFound` pattern that lists its fields, for
   example `NotFound(message, _)`. A `NotFound(..)` pattern needs no
   change.
3. Change `message(error)` to `get_message(error)`, and
   `kind_name(error)` to `get_kind_name(error)`. Change the names in
   your imports too.
4. Change `cause(error)` to `get_cause(error)`, and use its value
   directly. Remove the `Some` and the `None` cases around it.
5. Set the version range of `dream_errors` in your `gleam.toml` to
   `>= 2.0.0 and < 3.0.0`.

#### The type <a href="https://github.com/TrustBound/dream_errors/compare/1.0.0...2.0.0#diff-f5e5adeda95a1bd8fd02eab67f239b80289828eb55829b2d1b45a9e980ec09b5"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/src/dream_errors.gleam
+++ b/src/dream_errors.gleam
-  /// The thing asked for does not exist. Absence is a result, not a fault, so it has no cause.
-  NotFound(message: String)
-  /// Nothing happened, and running the whole operation again can succeed (a deadlock, a serialization failure).
-  /// `after_seconds` is the delay in seconds before the next try: `Some(n)` when the source knows it, else `None`.
-  /// A delay is zero or more. Dream sends no `retry-after` header for `None` or for a negative delay.
+  /// The thing asked for does not exist. The cause tells which thing, for
+  /// example a missing row or a missing table.
+  NotFound(message: String, cause: cause)
```

#### Build a NotFound with its cause, in the mapping function of the guide <a href="https://github.com/TrustBound/dream_errors/compare/1.0.0...2.0.0#diff-52285850c8e45b21266785c7dd236f26d6ebb1c95ff551be3e6e7b5c482d73fc"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/docs/guides/using-dream-errors.md
+++ b/docs/guides/using-dream-errors.md
-pub fn to_error(error: StoreError) -> Error(StoreError) {
+pub fn store_error_to_error(error: StoreError) -> Error(StoreError) {
   case error {
-    KeyMissing(key:) -> NotFound("no value for key " <> key)
+    KeyMissing(key:) -> NotFound("no value for key " <> key, error)
```

#### Read the message and the kind name <a href="https://github.com/TrustBound/dream_errors/compare/1.0.0...2.0.0#diff-ea4b836c6ee2071b34a612cbb2f4a5ece385b141a111cffd621ee2221edffe69"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/test/snippets/log_line.gleam
+++ b/test/snippets/log_line.gleam
-import dream_errors.{type Error, kind_name, message}
+import dream_errors.{type Error, get_kind_name, get_message}
 
 /// One log line for an error, for developers.
 pub fn log_line(error: Error(cause)) -> String {
-  kind_name(error) <> ": " <> message(error)
+  get_kind_name(error) <> ": " <> get_message(error)
 }
```

#### The cause function of 1.0.0 <a href="https://github.com/TrustBound/dream_errors/compare/1.0.0...2.0.0#diff-f5e5adeda95a1bd8fd02eab67f239b80289828eb55829b2d1b45a9e980ec09b5"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/src/dream_errors.gleam
+++ b/src/dream_errors.gleam
-pub fn cause(error: Error(cause)) -> Option(cause) {
-  case error {
-    NotFound(..) -> None
-    Retry(cause:, ..)
-    | Conflict(cause:, ..)
-    | Invalid(cause:, ..)
-    | Unavailable(cause:, ..)
-    | Timeout(cause:, ..)
-    | Failed(cause:, ..) -> Some(cause)
-  }
```

#### The get_cause function of 2.0.0 <a href="https://github.com/TrustBound/dream_errors/compare/1.0.0...2.0.0#diff-f5e5adeda95a1bd8fd02eab67f239b80289828eb55829b2d1b45a9e980ec09b5"><img align="right" alt="Tested diff" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-diff-lightgreen.svg?style=flat-square"></a>

```diff
--- a/src/dream_errors.gleam
+++ b/src/dream_errors.gleam
+pub fn get_cause(error: Error(cause)) -> cause {
+  error.cause
 }
```

### Testing
- 47 tests, 0 failed, and 18 of 18 lines of `src` covered (100.0%). `gleam test` took 0.51 seconds of wall time, and `scripts/coverage.escript` took 0.25 seconds. Machine: Apple M1 Max, 10 cores, 64 GB, macOS 27.2.1, OTP 29, Gleam 1.19.2.

## [1.0.0] - 2026-11-28

### Added
- `dream_errors.Error(cause)`, the shared error type of the Dream
  packages, with seven variants: `NotFound(message)`,
  `Retry(message, cause, after_seconds)`, `Conflict(message, cause)`,
  `Invalid(message, cause)`, `Unavailable(message, cause)`,
  `Timeout(message, cause)` and `Failed(message, cause)`. The `cause` is
  the package's own error. `NotFound` has no cause, because absence is a
  result, not a fault. `after_seconds` is `Some(n)` when the source knows
  the delay before the next try, else `None`.
- `message(error)`: the message, text for developers and logs only.
- `cause(error)`: `Some(cause)`, or `None` for `NotFound`.
- `map_cause(error, with)`: changes the cause, and keeps the variant,
  the message and the `after_seconds` of a `Retry`.
- `kind_name(error)`: the variant in snake case, for example
  `"not_found"`.
- The guide "Using dream_errors".

### Testing
- 44 tests, 0 failed, 100.0% line coverage (20 of 20 lines). The run took 0.58 seconds of wall time, and the runner reports 5 ms of test time. Mode: one `gleam test` with line coverage on. Machine: Apple M1 Max, 10 cores, 64 GB, macOS 26.5.1, OTP 29, Gleam 1.19.2.
