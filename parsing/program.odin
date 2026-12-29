package parsing

import "../lexing"

Program :: struct {
	statements: [dynamic]ProgramStatement,
}

ProgramStatement :: union {
	^Struct,
}

@(require_results)
parse_program :: proc(p: ^Parser) -> (program: ^Program, err: Error) {
	program = new(Program, p.arena_allocator)
	program.statements = make([dynamic]ProgramStatement, p.arena_allocator)
	skip_newlines_mode: Skip_Newlines_Mode = .Zero_Or_More
	for {
		skip_newlines(p, skip_newlines_mode) or_return
		skip_newlines_mode = .One_Or_More
		token := peek(p) or_break
		append(&program.statements, parse_program_statement(p, token) or_return)
	}
	return program, nil
}

@(require_results)
parse_program_statement :: proc(p: ^Parser, next: ^lexing.Token) -> (ProgramStatement, Error) {
	#partial switch next.kind {
	case .Struct:
		return parse_struct(p)
	}
	return nil, Unexpected_Token_Error{expected = .Struct, got = next}
}
