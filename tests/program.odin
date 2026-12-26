package tests

import "../lexing"
import "../parsing"
import "core:log"
import "core:testing"

@(test)
test_program :: proc(t: ^testing.T) {
	source :: `
  
    struct Person {}

    struct Student {}
    
  `

	result := lexing.lex(source)
	defer lexing.destroy(result)
	if !testing.expect(t, len(result.errors) == 0, "unexpected lex errors") do return

	parser := parsing.parser_make()
	defer parsing.destory(parser)
	program, err := parsing.parse(parser, result.tokens, parsing.parse_program)
	if !testing.expect(t, err == nil, "parsing failed") {
		log.fatal(err)
		return
	}

	if !testing.expect(t, len(program.statements) == 2, "unexpected number of program statements") do return
	for statement in program.statements {
		testing.expect(
			t,
			(statement.(^parsing.Struct) or_else nil) != nil,
			"unexpected non-struct statement",
		)
	}
}
