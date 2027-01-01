package analysis

import "../lexing"
import "../parsing"

Undefined_Identifier_Error :: struct {
	identifier: ^lexing.Token,
}

analyze_type :: proc(state: ^State, ast: ^parsing.Type) {
	type, ok := state.current_scope.types[ast.source]
	if !ok do error(state, Undefined_Identifier_Error{identifier = ast})
}
