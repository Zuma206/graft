package analysis

import "../parsing"

Struct :: struct {
	attributes: map[string]^parsing.Attribute,
	ast:        ^parsing.Struct,
}

@(require_results)
analyze_struct :: proc(state: ^State, ast: ^parsing.Struct) -> ^Struct {
	struct_def := new(Struct, state.arena_allocator)
	struct_def.attributes = make(
		map[string]^parsing.Attribute,
		len(ast.attributes),
		state.arena_allocator,
	)
	for attr in ast.attributes {
		if original, is_duplicate := struct_def.attributes[attr.identifier.source]; is_duplicate {
			err := Duplicate_Identifier_Error {
				original  = original.identifier,
				duplicate = attr.identifier,
			}
			error(state, err)
		}
		analyze_type(state, attr.type)
	}
	return struct_def
}
