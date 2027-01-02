package analysis

import "../lexing"
import "../parsing"

Undefined_Identifier_Error :: struct {
	identifier: ^lexing.Token,
}

analyze_type :: proc(state: ^State, ast: ^parsing.Type) {
	if ast.source in state.current_scope.types do return
	error(state, Undefined_Identifier_Error{identifier = ast})
}
