package tests

import "../lexing"
import "core:log"
import "core:testing"

@(test)
test_lex_succeeds :: proc(t: ^testing.T) {
	source :: "struct Person { } \n other {{}} test"
	expected := []lexing.Kind {
		.Struct,
		.Identifier,
		.OpenBrace,
		.CloseBrace,
		.Newline,
		.Identifier,
		.OpenBrace,
		.OpenBrace,
		.CloseBrace,
		.CloseBrace,
		.Identifier,
	}

	result := lexing.lex(source)
	defer lexing.destroy(result)
	testing.expect(t, len(result.errors) == 0, "unexpected lex errors")

	if !testing.expect(t, len(result.tokens) == len(expected), "unexpected number of tokens") do return
	for i := 0; i < len(result.tokens); i += 1 {
		testing.expect(t, result.tokens[i].kind == expected[i], "mismatched token kind")
	}
}

@(test)
test_lex_errors :: proc(t: ^testing.T) {
	source :: "{ !}\n$$$$```Test"
	expected := []string{"!", "$$$$```"}

	result := lexing.lex(source)
	defer lexing.destroy(result)

	if !testing.expect(t, len(result.errors) == len(expected), "unexpected number of errors") {
		log.warnf("got %d expected %d", len(result.errors), len(expected))
		return
	}
	for i := 0; i < len(expected); i += 1 {
		testing.expect(t, result.errors[i].source == expected[i], "mismatched error source")
	}
}
