package parsing

import "../lexing"
import "core:log"

Program :: struct {
	statements: [dynamic]ProgramStatement,
}

ProgramStatement :: union {
	^Struct,
}

parse_program :: proc(p: ^Parser, store: ^^Program) -> Error {
	program := new_store(store)
	program.statements = make([dynamic]ProgramStatement)
	require_newlines: Required = .Optional
	for {
		parse_newlines(p, require_newlines) or_return
		require_newlines = .Required
		token := peek(p) or_break
		append(&program.statements, parse_program_statement(p, token) or_return)
	}
	return nil
}

parse_program_statement :: proc(
	p: ^Parser,
	next: ^lexing.Token,
) -> (
	program_statement: ProgramStatement,
	err: Error,
) {
	#partial switch next.kind {
	case .Struct:
		struct_def: ^Struct
		parse_struct(p, &struct_def) or_return
		return struct_def, nil
	}
	return nil, Unexpected_Token_Error{expected = .Struct, got = next}
}
