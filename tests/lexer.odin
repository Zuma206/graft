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

	tokens, ok := lexer.lex(source)
	if !testing.expect(t, ok, "lex failed") do return
	defer delete(tokens)

	if !testing.expect(t, len(tokens) == len(expected), "unexpected number of tokens") do return
	for i := 0; i < len(tokens); i += 1 {
		testing.expect(t, tokens[i].kind == expected[i], "mismatched token kind")
	}
}
