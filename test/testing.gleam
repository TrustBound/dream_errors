//// The smallest test runner that the tests of Dream Errors need. Dream
//// Errors depends on no Dream package, so it does not use Dream Test.
////
//// Each test gives `Passed` or `Failed` with a reason. `run` prints one
//// line for each failed test and a summary, and stops the run with exit
//// status 1 when a test failed.

import gleam/int
import gleam/io
import gleam/list
import gleam/string

/// One test: what it protects, and the code that checks it.
pub type Test {
  Test(name: String, check: fn() -> Outcome)
}

/// The result of one test.
pub type Outcome {
  Passed
  Failed(reason: String)
}

/// Makes a test.
pub fn it(name: String, check: fn() -> Outcome) -> Test {
  Test(name:, check:)
}

/// Puts the name of a group before the name of each of its tests.
pub fn describe(group: String, tests: List(Test)) -> List(Test) {
  list.map(tests, fn(test_case) {
    Test(..test_case, name: group <> ": " <> test_case.name)
  })
}

/// Passes when `actual` equals `expected`. A failure shows the reason and
/// both values.
pub fn expect_equal(actual: value, expected: value, reason: String) -> Outcome {
  case actual == expected {
    True -> Passed
    False ->
      Failed(
        reason
        <> "\n    expected: "
        <> string.inspect(expected)
        <> "\n    actual:   "
        <> string.inspect(actual),
      )
  }
}

/// Runs each test, prints each failure and a summary, and stops with exit
/// status 1 when a test failed.
pub fn run(tests: List(Test)) -> Nil {
  let failures = list.filter(tests, fails)
  let failed = list.length(failures)
  io.println(
    int.to_string(list.length(tests))
    <> " tests, "
    <> int.to_string(failed)
    <> " failed",
  )
  case failed {
    0 -> Nil
    _ -> halt(1)
  }
}

fn fails(test_case: Test) -> Bool {
  case test_case.check() {
    Passed -> False
    Failed(reason:) -> {
      io.println("FAILED " <> test_case.name <> "\n    " <> reason)
      True
    }
  }
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
