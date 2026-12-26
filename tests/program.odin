package tests

import "../lexing"
import "../parsing"
import "core:log"
import "core:mem/virtual"
import "core:testing"

@(test)
test_program :: proc(t: ^testing.T) {
	source :: `
  
    struct Person {}

    struct Student {}
    
  `

	result, ok := lex_parse(t, parsing.parse_program, source)
	if !ok do return
	defer destroy(result)

	if !testing.expect(t, len(result.parse.statements) == 2, "unexpected number of program statements") do return
	for statement in result.parse.statements {
		testing.expect(
			t,
			(statement.(^parsing.Struct) or_else nil) != nil,
			"unexpected non-struct statement",
		)
	}
}
