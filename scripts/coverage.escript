#!/usr/bin/env escript
%% Measures the line coverage of `src` with `cover`, the coverage tool of
%% Erlang. It runs the tests, prints each line that no test runs, writes
%% build/coverage/coverage.json for the badge, and stops with exit status 1
%% below 100%. Run `gleam build` first. `make coverage` does both.

-define(EBIN_PATTERN, "build/dev/erlang/*/ebin").
-define(JSON_PATH, "build/coverage/coverage.json").
-define(MINIMUM_PERCENT, 100).

main(_Arguments) ->
    code:add_pathsa(filelib:wildcard(?EBIN_PATTERN)),
    {ok, _} = cover:start(),
    Modules = source_modules(),
    [{ok, _} = cover:compile_beam(Module) || Module <- Modules],
    dream_errors_test:main(),
    Lines = lists:append([line_counts(Module) || Module <- Modules]),
    Missing = [Line || {Line, 0} <- Lines],
    Total = length(Lines),
    Hit = Total - length(Missing),
    [io:format("not run: ~s:~b~n", [Source, Number]) || {Source, Number} <- Missing],
    Percent = percent(Hit, Total),
    io:format("coverage: ~b/~b lines (~.1f%)~n", [Hit, Total, Percent]),
    write_json(Hit, Total, Percent),
    halt(exit_status(Total, Missing)).

%% The Erlang module of each Gleam file in src: src/a/b.gleam is a@b.
source_modules() ->
    [module_name(Path) || Path <- filelib:wildcard("src/**/*.gleam")].

module_name(Path) ->
    Relative = string:prefix(filename:rootname(Path), "src/"),
    list_to_atom(lists:flatten(string:replace(Relative, "/", "@", all))).

%% One {{Source, Line}, Calls} for each line that can run.
line_counts(Module) ->
    {ok, Counts} = cover:analyse(Module, calls, line),
    Source = "src/" ++ lists:flatten(string:replace(atom_to_list(Module), "@", "/", all)) ++ ".gleam",
    [{{Source, Line}, Calls} || {{_, Line}, Calls} <- Counts, Line > 0].

percent(_Hit, 0) -> 0.0;
percent(Hit, Total) -> Hit * 100 / Total.

exit_status(0, _Missing) -> 1;
exit_status(_Total, []) -> 0;
exit_status(_Total, _Missing) -> 1.

write_json(Hit, Total, Percent) ->
    ok = filelib:ensure_dir(?JSON_PATH),
    Json = io_lib:format(
        "{\"total\":{\"lines_hit\":~b,\"lines_total\":~b,\"percent\":~.1f},\"minimum_percent\":~b}~n",
        [Hit, Total, Percent, ?MINIMUM_PERCENT]
    ),
    ok = file:write_file(?JSON_PATH, Json).
