package tests

import "../lexer"
import "core:testing"

@(test)
test_lex_succeeds :: proc(t: ^testing.T) {
	source :: "struct Person { } \n other {{}} test"
	expected := []lexer.Kind {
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

	result := lexer.lex(source)
	defer lexer.destroy(result)
	testing.expect(t, len(result.errors) == 0, "unexpected lex errors")

	if !testing.expect(t, len(result.tokens) == len(expected), "unexpected number of tokens") do return
	for i := 0; i < len(result.tokens); i += 1 {
		testing.expect(t, result.tokens[i].kind == expected[i], "mismatched token kind")
	}
}
