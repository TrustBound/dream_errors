//// The test run. `gleam test` runs it, and `scripts/coverage.escript`
//// runs it to measure the line coverage of `src`.

import dream_errors/error_test
import dream_errors/snippets_test
import gleam/list
import testing.{run}

pub fn main() -> Nil {
  run(list.flatten([error_test.tests(), snippets_test.tests()]))
}
