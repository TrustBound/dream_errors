# Using Dream Errors

Your package can fail in several ways, and the apps that use it must tell those ways apart. This guide gives the errors of a small store package the shared shape of Dream Errors. Then it handles them in an app: it answers the user, matches one exact case, writes a log line and joins the errors of two packages.

## Contents

- [Step 1: Map the error of your package](#step-1-map-the-error-of-your-package)
- [Step 2: Answer the user](#step-2-answer-the-user)
- [Step 3: Match one exact cause](#step-3-match-one-exact-cause)
- [Step 4: Write a log line](#step-4-write-a-log-line)
- [Step 5: Put the errors of two packages in one type](#step-5-put-the-errors-of-two-packages-in-one-type)
- [What each variant means](#what-each-variant-means)
- [Common pitfalls](#common-pitfalls)
- [Where to go next](#where-to-go-next)

## Step 1: Map the error of your package

The store package keeps its own error type, with one case for each thing that can go wrong. Add a `store_error_to_error` function that sends each case to one variant of the shared error. Put the store error in whole as the cause, so that a log and an exact match still have it. Name the function after your error type, with `_to_error` at the end. Then two packages never give one file two functions with the same name.

### Map a package error <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/store_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{type Error, Conflict, NotFound, Unavailable}

/// The error of a store package.
pub type StoreError {
  KeyMissing(key: String)
  KeyTaken(key: String)
  StoreDown(reason: String)
}

/// Maps a store error to the shared error, with the store error as the cause.
pub fn store_error_to_error(error: StoreError) -> Error(StoreError) {
  case error {
    KeyMissing(key:) -> NotFound("no value for key " <> key, error)
    KeyTaken(key:) -> Conflict("the key " <> key <> " has a value", error)
    StoreDown(reason:) -> Unavailable("the store is down: " <> reason, error)
  }
}
```

Every variant takes the cause, `NotFound` too. Two kinds of absence can mean different things. A search server can answer 404 for a missing document, which is normal. It can also answer 404 for a missing index, which means that the app is set up wrong. The cause lets code tell them apart without reading the message.

## Step 2: Answer the user

In the app, match on the variant to choose what happens. The app writes its own text for the user:

### Answer with a status and your own text <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/answer.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{
  type Error, Conflict, Failed, Invalid, NotFound, Retry, Timeout, Unavailable,
}

/// The status code and the text that an app shows for a shared error.
/// The text is the app's own text, never the message of the error.
pub fn answer(error: Error(cause)) -> #(Int, String) {
  case error {
    NotFound(..) -> #(404, "We could not find that.")
    Retry(..) -> #(503, "Please try again.")
    Conflict(..) -> #(409, "That exists already.")
    Invalid(..) -> #(400, "Please check your input.")
    Unavailable(..) | Timeout(..) -> #(503, "Please try again soon.")
    Failed(..) -> #(500, "Something went wrong.")
  }
}
```

For a missing key of the store, the answer is `#(404, "We could not find that.")`.

## Step 3: Match one exact cause

Match on the cause only when the app must tell one exact case apart, for example one key of the store:

### Match one exact cause <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/exact_cause.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{type Error, Conflict}
import snippets/store_error_to_error.{type StoreError, KeyTaken}

/// Whether an error is the clash of one exact key of the store.
pub fn is_taken(error: Error(StoreError), key: String) -> Bool {
  case error {
    Conflict(cause: KeyTaken(key: taken), ..) -> taken == key
    _ -> False
  }
}
```

## Step 4: Write a log line

The message is text for developers and logs. `get_kind_name` and `get_message` give one log line:

### Write a log line <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/log_line.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{type Error, get_kind_name, get_message}

/// One log line for an error, for developers.
pub fn log_line(error: Error(cause)) -> String {
  get_kind_name(error) <> ": " <> get_message(error)
}
```

For `Unavailable("connection refused", cause)`, the line is `unavailable: connection refused`. To log the store error itself, `get_cause` gives it.

## Step 5: Put the errors of two packages in one type

The cause of a store error is a `StoreError`, and the cause of another package is its own type. When one function of the app calls both packages, give the app one cause type with a variant for each package. `map_cause` changes the cause, and keeps the variant and the message:

### Put a store error into the error of the app <a href="https://github.com/TrustBound/dream_errors/blob/2.0.0/test/snippets/map_cause.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```gleam
import dream_errors.{type Error, map_cause}
import snippets/store_error_to_error.{type StoreError}

/// The causes of the app: one variant for each package that the app uses.
pub type AppCause {
  Store(StoreError)
  Search(String)
}

/// Puts a store error into the error type of the app.
pub fn from_store(error: Error(StoreError)) -> Error(AppCause) {
  map_cause(error, Store)
}
```

## What each variant means

| Variant | Meaning | A package uses it when |
| --- | --- | --- |
| `NotFound` | The thing asked for does not exist. | A query finds no row, a key has no value, a server answers 404. |
| `Retry` | Nothing happened, and the same operation can succeed when it runs again. `after_seconds` is the delay before the next try, or `None` when the source does not know it. | A database rolls a transaction back for a deadlock (`None`). A server answers 503 or 429 with a `retry-after` delay (`Some(n)`). |
| `Conflict` | The write clashes with existing state. | A unique key is taken, a table exists already, a version check fails. |
| `Invalid` | The input of the caller broke a rule. | A value is out of range, a check constraint fails, a request is malformed. |
| `Unavailable` | A dependency could not be reached. | A connection is refused, the pool is empty, a host does not resolve. |
| `Timeout` | A deadline passed. | A query, a request or a checkout takes longer than its limit. |
| `Failed` | Anything else. | Every other failure, for example a syntax error or a decode error. |

Every variant carries the error of the package as its cause. Pick the first variant in the table that is true.

## Common pitfalls

- **Showing the message to users.** The message can name tables, columns, hosts and keys, and it can hold parts of the input. Never put it in an HTTP response. Show your own text, as in step 2.
- **Using `Failed` for a case that another variant names.** An app then cannot tell the cases apart. Use `Failed` only when no other variant is true.
- **Reading the message to find the case.** The text of a message can change in any release. Match on the variant and the cause, as in step 3.

## Where to go next

- The [API reference on HexDocs](https://hexdocs.pm/dream_errors/dream_errors.html) documents each function, with an example.
- The [changelog](https://github.com/TrustBound/dream_errors/blob/main/CHANGELOG.md) lists the changes of each release, with the steps to upgrade.
