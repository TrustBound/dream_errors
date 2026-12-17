# Dream Errors Makefile

.PHONY: test coverage build format check check-snippets docs clean

# Run the tests.
test:
	@gleam test

# Run the tests and measure the line coverage of src (fails below 100%).
coverage:
	@gleam build
	@escript scripts/coverage.escript

build:
	@gleam build --warnings-as-errors

format:
	@gleam format src test standards/src

# Run everything CI runs: format check, build, tests with coverage, docs
# build and the snippet check
check:
	@gleam format --check src test standards/src
	@gleam build --warnings-as-errors
	@gleam test
	@escript scripts/coverage.escript
	@gleam docs build
	@cd standards && gleam run

# Check each code block of the docs from the project in standards/.
check-snippets:
	@cd standards && gleam run

docs:
	@gleam docs build

clean:
	@gleam clean
	@cd standards && gleam clean
	@rm -f erl_crash.dump
