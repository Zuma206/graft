package analysis

import "../parsing"
import "core:slice"

Program :: struct {
	ast:   ^parsing.Program,
	scope: ^Scope,
}

analyze_program :: proc(state: ^State, ast: ^parsing.Program) -> ^Program {
	program := new(Program, state.arena_allocator)
	program.scope = state.current_scope
	program.ast = ast
	prescan_program_statements(state, ast.statements[:])
	analyze_program_statements(state, ast.statements[:])
	analyze_non_analyzed_types(state)
	return program
}

prescan_program_statements :: proc(state: ^State, statements: []parsing.ProgramStatement) {
	for statement in statements {
		switch statement in statement {
		case ^parsing.Struct:
			define_type(state, Non_Analyzed_Type(statement))
		}
	}
}

analyze_program_statements :: proc(state: ^State, statements: []parsing.ProgramStatement) {
	for statement in statements {
		switch statement in statement {
		case ^parsing.Struct:
			define_type(state, Analyzed_Type(analyze_struct(state, statement)))
		}
	}
}

analyze_non_analyzed_types :: proc(state: ^State) {
	type_names := make([dynamic]string, len(state.current_scope.non_analyzed_types))
	defer delete(type_names)
	for type_name in state.current_scope.non_analyzed_types do append(&type_names, type_name)
	slice.sort(type_names[:])
	for type_name in type_names do get_analyzed_type(state, type_name)
}
