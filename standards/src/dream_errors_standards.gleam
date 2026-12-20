//// Checks each code block of the docs of Dream Errors with Dream Snippets.
////
//// Dream Errors depends on no Dream package, also not for its tests, so
//// this small project of its own holds the tools that check it. Run it
//// from this folder with `gleam run`. It checks the parent folder: the
//// settings come from `../gleam.toml`, and Git runs there.

import dream_snippets.{check_project, output}
import gleam/io
import gleam/list

/// The folder of Dream Errors, from this folder.
const package_directory = ".."

pub fn main() -> Nil {
  let result = output(check_project(package_directory))
  list.each(result.standard_output, io.println)
  list.each(result.standard_error, io.println_error)
  stop(result.exit_status)
}

fn stop(status: Int) -> Nil {
  case status {
    0 -> Nil
    _ -> halt(status)
  }
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
