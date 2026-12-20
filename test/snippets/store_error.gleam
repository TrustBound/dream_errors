import dream_errors.{type Error, get_cause}
import snippets/store_error_to_error.{type StoreError}

/// The store error inside a shared error, for the log of the store.
pub fn store_error(error: Error(StoreError)) -> StoreError {
  get_cause(error)
}
