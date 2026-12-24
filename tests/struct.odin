package tests

import "../lexer"
import "../parsing"
import "core:testing"

@(test)
test_parse_struct :: proc(t: ^testing.T) {
	result := lexer.lex("")
	defer lexer.destroy(result)
	testing.expect(t, len(result.errors) == 0, "unexpected lex errors")
	parser := parsing.parser_make()
}
