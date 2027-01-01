package analysis

import "../parsing"

analyze_struct :: proc(state: ^State, ast: ^parsing.Struct) {
	attributes := make(map[string]^parsing.Attribute, len(ast.attributes))
	defer delete(attributes)
	for attribute in ast.attributes {
		if original, is_duplicate := attributes[attribute.identifier.source]; is_duplicate {
			err := Duplicate_Identifier_Error {
				original  = original.identifier,
				duplicate = attribute.identifier,
			}
			error(state, err)
		}
		analyze_type(state, attribute.type)
	}
}
