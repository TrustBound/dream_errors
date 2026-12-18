# Dream Errors 2.0.0 Release Notes

**Release Date:** not released yet

This release gives every variant of the shared error a cause, `NotFound` too. Code can now tell one kind of absence from another by its type, for example a missing document from a missing search index. The functions that read a property now start with `get_`, as in every Dream package.

## Key Highlights

- **Every variant has a cause**: `NotFound(message, cause)`, like the other six variants
- **Readers start with `get_`**: `get_message`, `get_cause` and `get_kind_name`
- **A simpler cause**: `get_cause(error)` gives the cause itself, not an `Option`
- **A breaking change**: five short steps upgrade a package or an app

## What's New

### NotFound carries a cause

A search server can answer 404 for a missing document, which is normal. It can also answer 404 for a missing index, which means that the app is set up wrong. In 1.0.0 only the message told the two apart. Now the package puts its own error in the `NotFound`, so code can match on it.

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

### Readers start with get_

Every Dream package names a function that reads a property `get_` with the property. `get_message`, `get_cause` and `get_kind_name` follow that rule, so their names say what they read when you import them unqualified.

### The cause of every variant

`cause(error)` returned an `Option` only because a `NotFound` had no cause. Now `get_cause(error)` gives the cause of every variant.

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

### Every function has a tested example

Each public function has a doc comment with an example on HexDocs. The tests run each example, and Dream Snippets checks that each doc block is the same as the tested file.

### The mapping function has the name of the error type

The examples call the mapping function `store_error_to_error`, not `to_error`. Name yours after your own error type. Then two packages never give one file two functions with the same name.

## Removed

- `message(error)`: use `get_message(error)`
- `cause(error)`: use `get_cause(error)`, which gives the cause, not an `Option`
- `kind_name(error)`: use `get_kind_name(error)`

## Testing

- 47 tests, 0 failed, and 18 of 18 lines of `src` covered (100.0%). `gleam test` took 0.51 seconds of wall time, and `scripts/coverage.escript` took 0.25 seconds. Machine: Apple M1 Max, 10 cores, 64 GB, macOS 27.2.1, OTP 29, Gleam 1.19.2.
- The tests are plain Gleam tests, with no test package. `scripts/coverage.escript` measures the line coverage with `cover`, the coverage tool of Erlang, and fails below 100%
- The tests also run each code block of the README, the guide and the doc comments

## Upgrading

### Migration Guide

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

## Documentation

- [Dream Errors on HexDocs](https://hexdocs.pm/dream_errors) - v2.0.0
- [README](https://github.com/TrustBound/dream_errors/blob/main/README.md)
- [Using Dream Errors](https://github.com/TrustBound/dream_errors/blob/main/docs/guides/using-dream-errors.md)
- [Changelog](https://github.com/TrustBound/dream_errors/blob/main/CHANGELOG.md)

## Community

- [Discussions](https://github.com/TrustBound/dream/discussions)
- [Report Issues](https://github.com/TrustBound/dream_errors/issues)
- [Contributing Guide](https://github.com/TrustBound/dream_errors/blob/main/CONTRIBUTING.md)
