//// The shared error type of the Dream ecosystem.
////
//// Each Dream package maps its own error to `Error(cause)`, and keeps its
//// own error whole as the `cause`. An app then matches on one type, and a
//// log still gets the exact error of the package.
////
//// The message of each variant is text for developers and logs. It is
//// never text for the users of an app: it can name tables, constraints,
//// hosts and keys. Show your own text to users.
////
//// ### Map a package error <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/store_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream_errors.{type Error, Conflict, NotFound, Unavailable}
////
//// /// The error of a store package.
//// pub type StoreError {
////   KeyMissing(key: String)
////   KeyTaken(key: String)
////   StoreDown(reason: String)
//// }
////
//// /// Maps a store error to the shared error, with the store error as the cause.
//// pub fn store_error_to_error(error: StoreError) -> Error(StoreError) {
////   case error {
////     KeyMissing(key:) -> NotFound("no value for key " <> key, error)
////     KeyTaken(key:) -> Conflict("the key " <> key <> " has a value", error)
////     StoreDown(reason:) -> Unavailable("the store is down: " <> reason, error)
////   }
//// }
//// ```

import gleam/option.{type Option}

/// What went wrong, in terms that every Dream package shares.
///
/// Each variant has two fields. `message` is text for developers and logs,
/// never for the users of an app. `cause` is the package's own error, kept
/// whole for logs and for exact matches. A `Retry` also has
/// `after_seconds`.
pub type Error(cause) {
  /// The thing asked for does not exist. The cause tells which thing, for
  /// example a missing row or a missing table.
  NotFound(message: String, cause: cause)
  /// Nothing happened, and the same operation can succeed when it runs
  /// again, for example after a deadlock or a serialization failure.
  /// `after_seconds` is the delay before the next try: `Some(n)` when the
  /// source knows it, else `None`. A delay is zero or more. Dream sends no
  /// `retry-after` header for `None` or for a negative delay.
  Retry(message: String, cause: cause, after_seconds: Option(Int))
  /// The write clashes with existing state, for example a unique key or a
  /// table that exists.
  Conflict(message: String, cause: cause)
  /// The input of the caller broke a rule.
  Invalid(message: String, cause: cause)
  /// A dependency could not be reached, for example a refused connection
  /// or an empty pool.
  Unavailable(message: String, cause: cause)
  /// A deadline passed.
  Timeout(message: String, cause: cause)
  /// Anything else.
  Failed(message: String, cause: cause)
}

/// Gets the message of an error.
///
/// Returns the text for developers and logs. Never show it to the users of
/// an app: it can name tables, hosts and keys.
///
/// ### Write a log line <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/log_line.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{type Error, get_kind_name, get_message}
///
/// /// One log line for an error, for developers.
/// pub fn log_line(error: Error(cause)) -> String {
///   get_kind_name(error) <> ": " <> get_message(error)
/// }
/// ```
pub fn get_message(error: Error(cause)) -> String {
  error.message
}

/// Gets the cause of an error.
///
/// Returns the package's own error, as the package gave it. Every variant
/// has a cause.
///
/// ### Read the error of the store <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/store_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{type Error, get_cause}
/// import snippets/store_error_to_error.{type StoreError}
///
/// /// The store error inside a shared error, for the log of the store.
/// pub fn store_error(error: Error(StoreError)) -> StoreError {
///   get_cause(error)
/// }
/// ```
pub fn get_cause(error: Error(cause)) -> cause {
  error.cause
}

/// Changes the cause of an error with `with`.
///
/// Returns an error of the same variant, with the same message and, for a
/// `Retry`, the same `after_seconds`. Only the cause changes.
///
/// ### Put a store error into the error of the app <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/map_cause.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{type Error, map_cause}
/// import snippets/store_error_to_error.{type StoreError}
///
/// /// The causes of the app: one variant for each package that the app uses.
/// pub type AppCause {
///   Store(StoreError)
///   Search(String)
/// }
///
/// /// Puts a store error into the error type of the app.
/// pub fn from_store(error: Error(StoreError)) -> Error(AppCause) {
///   map_cause(error, Store)
/// }
/// ```
pub fn map_cause(error: Error(a), with: fn(a) -> b) -> Error(b) {
  case error {
    NotFound(message:, cause:) -> NotFound(message:, cause: with(cause))
    Retry(message:, cause:, after_seconds:) ->
      Retry(message:, cause: with(cause), after_seconds:)
    Conflict(message:, cause:) -> Conflict(message:, cause: with(cause))
    Invalid(message:, cause:) -> Invalid(message:, cause: with(cause))
    Unavailable(message:, cause:) -> Unavailable(message:, cause: with(cause))
    Timeout(message:, cause:) -> Timeout(message:, cause: with(cause))
    Failed(message:, cause:) -> Failed(message:, cause: with(cause))
  }
}

/// Gets the name of the variant of an error, for logs and metrics.
///
/// Returns the name in snake case: `"not_found"`, `"retry"`, `"conflict"`,
/// `"invalid"`, `"unavailable"`, `"timeout"` or `"failed"`.
///
/// ### Write a log line <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/log_line.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_errors.{type Error, get_kind_name, get_message}
///
/// /// One log line for an error, for developers.
/// pub fn log_line(error: Error(cause)) -> String {
///   get_kind_name(error) <> ": " <> get_message(error)
/// }
/// ```
pub fn get_kind_name(error: Error(cause)) -> String {
  case error {
    NotFound(..) -> "not_found"
    Retry(..) -> "retry"
    Conflict(..) -> "conflict"
    Invalid(..) -> "invalid"
    Unavailable(..) -> "unavailable"
    Timeout(..) -> "timeout"
    Failed(..) -> "failed"
  }
}
