//// Tests for the code of the docs: each file of `test/snippets` that the
//// README, the guide and the doc comments show.

import dream_errors.{
  Conflict, Failed, Invalid, NotFound, Retry, Timeout, Unavailable,
}
import gleam/list
import gleam/option.{None}
import snippets/answer.{answer}
import snippets/exact_cause.{is_taken}
import snippets/log_line.{log_line}
import snippets/map_cause.{Store, from_store}
import snippets/store_error.{store_error}
import snippets/store_error_to_error.{
  KeyMissing, KeyTaken, StoreDown, store_error_to_error,
}
import testing.{type Test, describe, expect_equal, it}

pub fn tests() -> List(Test) {
  list.flatten([
    describe("mapping a store error", store_error_to_error_tests()),
    describe("answering the user of an app", answer_tests()),
    describe("matching one exact cause", exact_cause_tests()),
    describe("writing a log line", log_line_tests()),
    describe("reading the error of the store", store_error_tests()),
    describe(
      "putting a store error into the error of the app",
      map_cause_tests(),
    ),
  ])
}

fn store_error_to_error_tests() -> List(Test) {
  [
    it("reports a missing key as a missing thing, with the key", fn() {
      // Arrange
      let store_error = KeyMissing("a")

      // Act
      let found = store_error_to_error(store_error)

      // Assert
      expect_equal(
        found,
        NotFound("no value for key a", KeyMissing("a")),
        "Expected NotFound(\"no value for key a\", KeyMissing(\"a\"))",
      )
    }),
    it("reports a taken key as a clash, with the key", fn() {
      // Arrange
      let store_error = KeyTaken("a")

      // Act
      let found = store_error_to_error(store_error)

      // Assert
      expect_equal(
        found,
        Conflict("the key a has a value", KeyTaken("a")),
        "Expected Conflict(\"the key a has a value\", KeyTaken(\"a\"))",
      )
    }),
    it("reports a store that is down as unreachable, with the reason", fn() {
      // Arrange
      let store_error = StoreDown("no disk")

      // Act
      let found = store_error_to_error(store_error)

      // Assert
      expect_equal(
        found,
        Unavailable("the store is down: no disk", StoreDown("no disk")),
        "Expected Unavailable(\"the store is down: no disk\", StoreDown(\"no disk\"))",
      )
    }),
  ]
}

fn answer_tests() -> List(Test) {
  [
    it("answers a missing thing with status 404 and its own text", fn() {
      // Arrange
      let error = NotFound("no user 7", Nil)

      // Act
      let found = answer(error)

      // Assert
      expect_equal(
        found,
        #(404, "We could not find that."),
        "Expected #(404, \"We could not find that.\")",
      )
    }),
    it(
      "answers an operation to try again with status 503 and its own text",
      fn() {
        // Arrange
        let error = Retry("deadlock detected", Nil, None)

        // Act
        let found = answer(error)

        // Assert
        expect_equal(
          found,
          #(503, "Please try again."),
          "Expected #(503, \"Please try again.\")",
        )
      },
    ),
    it(
      "answers a clash with existing state with status 409 and its own text",
      fn() {
        // Arrange
        let error = Conflict("email taken", Nil)

        // Act
        let found = answer(error)

        // Assert
        expect_equal(
          found,
          #(409, "That exists already."),
          "Expected #(409, \"That exists already.\")",
        )
      },
    ),
    it("answers input that broke a rule with status 400 and its own text", fn() {
      // Arrange
      let error = Invalid("age below zero", Nil)

      // Act
      let found = answer(error)

      // Assert
      expect_equal(
        found,
        #(400, "Please check your input."),
        "Expected #(400, \"Please check your input.\")",
      )
    }),
    it("answers an unreachable service with status 503 and its own text", fn() {
      // Arrange
      let error = Unavailable("connection refused", Nil)

      // Act
      let found = answer(error)

      // Assert
      expect_equal(
        found,
        #(503, "Please try again soon."),
        "Expected #(503, \"Please try again soon.\")",
      )
    }),
    it("answers a passed deadline with status 503 and its own text", fn() {
      // Arrange
      let error = Timeout("no answer in 5 s", Nil)

      // Act
      let found = answer(error)

      // Assert
      expect_equal(
        found,
        #(503, "Please try again soon."),
        "Expected #(503, \"Please try again soon.\")",
      )
    }),
    it("answers any other failure with status 500 and its own text", fn() {
      // Arrange
      let error = Failed("disk full", Nil)

      // Act
      let found = answer(error)

      // Assert
      expect_equal(
        found,
        #(500, "Something went wrong."),
        "Expected #(500, \"Something went wrong.\")",
      )
    }),
  ]
}

fn exact_cause_tests() -> List(Test) {
  [
    it("finds the clash of the same key", fn() {
      // Arrange
      let error = Conflict("taken", KeyTaken("a"))

      // Act
      let found = is_taken(error, "a")

      // Assert
      expect_equal(found, True, "Expected the clash of key a")
    }),
    it("ignores the clash of another key", fn() {
      // Arrange
      let error = Conflict("taken", KeyTaken("b"))

      // Act
      let found = is_taken(error, "a")

      // Assert
      expect_equal(found, False, "Expected no match for key b")
    }),
    it("ignores another kind of error with the same cause", fn() {
      // Arrange
      let error = NotFound("no value for key a", KeyTaken("a"))

      // Act
      let found = is_taken(error, "a")

      // Assert
      expect_equal(
        found,
        False,
        "Expected no match for an error that is not a clash",
      )
    }),
  ]
}

fn log_line_tests() -> List(Test) {
  [
    it("starts with the kind and ends with the message", fn() {
      // Arrange
      let error = Unavailable("connection refused", Nil)

      // Act
      let found = log_line(error)

      // Assert
      expect_equal(
        found,
        "unavailable: connection refused",
        "Expected \"unavailable: connection refused\"",
      )
    }),
  ]
}

fn store_error_tests() -> List(Test) {
  [
    it("gives the store error of a missing key", fn() {
      // Arrange
      let error = NotFound("no value for key a", KeyMissing("a"))

      // Act
      let found = store_error(error)

      // Assert
      expect_equal(found, KeyMissing("a"), "Expected KeyMissing(\"a\")")
    }),
  ]
}

fn map_cause_tests() -> List(Test) {
  [
    it("keeps a clash a clash, with the store error inside", fn() {
      // Arrange
      let error = Conflict("the key a has a value", KeyTaken("a"))

      // Act
      let found = from_store(error)

      // Assert
      expect_equal(
        found,
        Conflict("the key a has a value", Store(KeyTaken("a"))),
        "Expected the cause Store(KeyTaken(\"a\"))",
      )
    }),
    it("keeps a missing thing missing, with the store error inside", fn() {
      // Arrange
      let error = NotFound("no value for key a", KeyMissing("a"))

      // Act
      let found = from_store(error)

      // Assert
      expect_equal(
        found,
        NotFound("no value for key a", Store(KeyMissing("a"))),
        "Expected the cause Store(KeyMissing(\"a\"))",
      )
    }),
  ]
}
