package parsing

import "../lexing"

Struct :: struct {
	identifier:      ^lexing.Token,
	attributes:      map[string]^Attribute,
	attribute_array: [dynamic]^Attribute,
}

Duplicate_Struct_Member_Error :: struct {
	original:  ^Attribute,
	duplicate: ^Attribute,
}

@(require_results)
parse_struct :: proc(p: ^Parser, store: ^^Struct = nil) -> Error {
	struct_ast := new_ast(p, store)
	struct_ast.attribute_array = make([dynamic]^Attribute)
	struct_ast.attributes = make(map[string]^Attribute)

	parse_token(p, .Struct) or_return
	parse_token(p, .Identifier, .Required, &struct_ast.identifier) or_return
	parse_token(p, .OpenBrace) or_return
	parse_token(p, .Newline, .Optional) or_return
	for !is_token(p, .CloseBrace) {
		attribute: ^Attribute
		parse_attribute(p, &attribute) or_return
		original, is_duplicate := struct_ast.attributes[attribute.identifier.source]
		if is_duplicate do return Duplicate_Struct_Member_Error{original = original, duplicate = attribute}
		struct_ast.attributes[attribute.identifier.source] = attribute
		append(&struct_ast.attribute_array, attribute)
	}
	parse_token(p, .CloseBrace) or_return
	return nil
}

Attribute :: struct {
	identifier: ^lexing.Token,
	type:       ^Type,
}

@(require_results)
parse_attribute :: proc(p: ^Parser, store: ^^Attribute = nil) -> Error {
	value := new_ast(p, store)
	parse_token(p, .Identifier, .Required, &value.identifier) or_return
	parse_type(p, &value.type) or_return
	return nil
}
