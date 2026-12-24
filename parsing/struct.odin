package parsing

import "../lexing"

Struct :: struct {
	identifier: ^lexing.Token,
	attributes: [dynamic]^Attribute,
}

@(require_results)
parse_struct :: proc(p: ^Parser, store: ^^Struct = nil) -> Error {
	struct_ast := new_ast(p, store)
	struct_ast.attributes = make([dynamic]^Attribute)

	parse_token(p, .Struct) or_return
	parse_token(p, .Identifier, .Required, &struct_ast.identifier) or_return
	parse_token(p, .OpenBrace) or_return
	parse_token(p, .Newline, .Optional) or_return
	for !is_token(p, .CloseBrace) {
		if (len(struct_ast.attributes) != 0) do parse_token(p, .Newline) or_return
		attribute: ^Attribute
		parse_attribute(p, &attribute) or_return
		append(&struct_ast.attributes, attribute)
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
