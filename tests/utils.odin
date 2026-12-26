package tests

import "../lexing"
import "../parsing"
import "core:log"
import "core:mem"
import "core:mem/virtual"
import "core:testing"

expect :: proc {
	expect_string,
	expect_value,
}

expect_string :: proc(t: ^testing.T, name: string, got: string, expected: string) -> bool {
	return testing.expectf(
		t,
		got == expected,
		"unexpected %s: got %q expected %q",
		name,
		got,
		expected,
	)
}

expect_value :: proc(t: ^testing.T, name: string, got: $T, expected: T) -> bool {
	return testing.expectf(
		t,
		got == expected,
		"unexpected %s: got %v expected %v",
		name,
		got,
		expected,
	)
}

Lex_Parse_Result :: struct($T: typeid) {
	lex:       lexing.Result,
	arena:     virtual.Arena,
	allocator: mem.Allocator,
	parse:     T,
}

lex_parse :: proc(
	t: ^testing.T,
	parse: proc(p: ^parsing.Parser) -> ($T, parsing.Error),
	source: string,
) -> (
	^Lex_Parse_Result(T),
	bool,
) {
	result := new(Lex_Parse_Result(T))
	result.lex = lexing.lex(source)
	expect(t, "lex errors", len(result.lex.errors), 0)
	arena_err := virtual.arena_init_growing(&result.arena)
	if !expect(t, "arena allocation error", arena_err, nil) {
		log.fatal(arena_err)
		lexing.destroy(result.lex)
		free(result)
		return nil, false
	}
	result.allocator = virtual.arena_allocator(&result.arena)
	err: parsing.Error
	result.parse, err = parsing.parse(result.allocator, result.lex.tokens, parse)
	if !expect(t, "parse error", err, nil) {
		destroy(result)
		log.fatal(err)
		return nil, false
	}
	return result, true
}

destroy :: proc(result: ^Lex_Parse_Result($T)) {
	virtual.arena_destroy(&result.arena)
	lexing.destroy(result.lex)
	free(result)
}
