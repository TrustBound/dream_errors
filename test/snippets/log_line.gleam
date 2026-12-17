import dream_errors.{type Error, get_kind_name, get_message}

/// One log line for an error, for developers.
pub fn log_line(error: Error(cause)) -> String {
  get_kind_name(error) <> ": " <> get_message(error)
}
