//// Tests for the public API of Dream Errors.

import dream_errors.{
  Conflict, Failed, Invalid, NotFound, Retry, Timeout, Unavailable, get_cause,
  get_kind_name, get_message, map_cause,
}
import gleam/list
import gleam/option.{None, Some}
import gleam/string.{length}
import testing.{type Test, describe, expect_equal, it}

pub fn tests() -> List(Test) {
  list.flatten([
    describe("reading the message", message_tests()),
    describe("reading the cause", cause_tests()),
    describe("changing the cause", map_cause_tests()),
    describe("naming the kind for logs", kind_name_tests()),
  ])
}

fn message_tests() -> List(Test) {
  [
    it("reads the message of a missing thing", fn() {
      // Arrange
      let error = NotFound("no user 7", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(found, "no user 7", "Expected the message \"no user 7\"")
    }),
    it("reads the message of an operation to try again", fn() {
      // Arrange
      let error = Retry("deadlock detected", "the cause", Some(30))

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(
        found,
        "deadlock detected",
        "Expected the message \"deadlock detected\"",
      )
    }),
    it("reads the message of a clash with existing state", fn() {
      // Arrange
      let error = Conflict("email taken", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(found, "email taken", "Expected the message \"email taken\"")
    }),
    it("reads the message of input that broke a rule", fn() {
      // Arrange
      let error = Invalid("age below zero", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(
        found,
        "age below zero",
        "Expected the message \"age below zero\"",
      )
    }),
    it("reads the message of an unreachable service", fn() {
      // Arrange
      let error = Unavailable("connection refused", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(
        found,
        "connection refused",
        "Expected the message \"connection refused\"",
      )
    }),
    it("reads the message of a passed deadline", fn() {
      // Arrange
      let error = Timeout("no answer in 5 s", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(
        found,
        "no answer in 5 s",
        "Expected the message \"no answer in 5 s\"",
      )
    }),
    it("reads the message of any other failure", fn() {
      // Arrange
      let error = Failed("disk full", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(found, "disk full", "Expected the message \"disk full\"")
    }),
    it("keeps an empty message as it is", fn() {
      // Arrange
      let error = Failed("", "the cause")

      // Act
      let found = get_message(error)

      // Assert
      expect_equal(found, "", "Expected an empty message")
    }),
  ]
}

fn cause_tests() -> List(Test) {
  [
    it("reads the cause of a missing thing", fn() {
      // Arrange
      let error = NotFound("no user 7", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of an operation to try again", fn() {
      // Arrange
      let error = Retry("deadlock detected", "the cause", Some(30))

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of a clash with existing state", fn() {
      // Arrange
      let error = Conflict("email taken", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of input that broke a rule", fn() {
      // Arrange
      let error = Invalid("age below zero", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of an unreachable service", fn() {
      // Arrange
      let error = Unavailable("connection refused", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of a passed deadline", fn() {
      // Arrange
      let error = Timeout("no answer in 5 s", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
    it("reads the cause of any other failure", fn() {
      // Arrange
      let error = Failed("disk full", "the cause")

      // Act
      let found = get_cause(error)

      // Assert
      expect_equal(found, "the cause", "Expected the cause")
    }),
  ]
}

fn map_cause_tests() -> List(Test) {
  [
    it("changes the cause of a missing thing and keeps the rest", fn() {
      // Arrange
      let error = NotFound("no user 7", "the cause")

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        NotFound("no user 7", 9),
        "Expected NotFound(\"no user 7\", 9)",
      )
    }),
    it(
      "changes the cause of an operation to try again and keeps the rest",
      fn() {
        // Arrange
        let error = Retry("deadlock detected", "the cause", Some(30))

        // Act
        let found = map_cause(error, length)

        // Assert
        expect_equal(
          found,
          Retry("deadlock detected", 9, Some(30)),
          "Expected Retry(\"deadlock detected\", 9, Some(30))",
        )
      },
    ),
    it(
      "changes the cause of a clash with existing state and keeps the rest",
      fn() {
        // Arrange
        let error = Conflict("email taken", "the cause")

        // Act
        let found = map_cause(error, length)

        // Assert
        expect_equal(
          found,
          Conflict("email taken", 9),
          "Expected Conflict(\"email taken\", 9)",
        )
      },
    ),
    it("changes the cause of input that broke a rule and keeps the rest", fn() {
      // Arrange
      let error = Invalid("age below zero", "the cause")

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        Invalid("age below zero", 9),
        "Expected Invalid(\"age below zero\", 9)",
      )
    }),
    it("changes the cause of an unreachable service and keeps the rest", fn() {
      // Arrange
      let error = Unavailable("connection refused", "the cause")

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        Unavailable("connection refused", 9),
        "Expected Unavailable(\"connection refused\", 9)",
      )
    }),
    it("changes the cause of a passed deadline and keeps the rest", fn() {
      // Arrange
      let error = Timeout("no answer in 5 s", "the cause")

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        Timeout("no answer in 5 s", 9),
        "Expected Timeout(\"no answer in 5 s\", 9)",
      )
    }),
    it("changes the cause of any other failure and keeps the rest", fn() {
      // Arrange
      let error = Failed("disk full", "the cause")

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        Failed("disk full", 9),
        "Expected Failed(\"disk full\", 9)",
      )
    }),
    it("keeps an unknown delay of an operation to try again", fn() {
      // Arrange
      let error = Retry("deadlock detected", "the cause", None)

      // Act
      let found = map_cause(error, length)

      // Assert
      expect_equal(
        found,
        Retry("deadlock detected", 9, None),
        "Expected Retry(\"deadlock detected\", 9, None)",
      )
    }),
  ]
}

fn kind_name_tests() -> List(Test) {
  [
    it("names a missing thing not_found", fn() {
      // Arrange
      let error = NotFound("no user 7", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "not_found", "Expected \"not_found\"")
    }),
    it("names an operation to try again retry", fn() {
      // Arrange
      let error = Retry("deadlock detected", "the cause", Some(30))

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "retry", "Expected \"retry\"")
    }),
    it("names a clash with existing state conflict", fn() {
      // Arrange
      let error = Conflict("email taken", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "conflict", "Expected \"conflict\"")
    }),
    it("names input that broke a rule invalid", fn() {
      // Arrange
      let error = Invalid("age below zero", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "invalid", "Expected \"invalid\"")
    }),
    it("names an unreachable service unavailable", fn() {
      // Arrange
      let error = Unavailable("connection refused", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "unavailable", "Expected \"unavailable\"")
    }),
    it("names a passed deadline timeout", fn() {
      // Arrange
      let error = Timeout("no answer in 5 s", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "timeout", "Expected \"timeout\"")
    }),
    it("names any other failure failed", fn() {
      // Arrange
      let error = Failed("disk full", "the cause")

      // Act
      let found = get_kind_name(error)

      // Assert
      expect_equal(found, "failed", "Expected \"failed\"")
    }),
  ]
}
