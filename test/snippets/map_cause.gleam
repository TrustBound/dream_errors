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
