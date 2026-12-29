package parsing

import "../lexing"

Struct :: struct {
	identifier: ^lexing.Token,
	attributes: [dynamic]^Attribute,
}

@(require_results)
parse_struct :: proc(p: ^Parser) -> (struct_ast: ^Struct, err: Error) {
	struct_ast = new(Struct, p.arena_allocator)
	struct_ast.attributes = make([dynamic]^Attribute, p.arena_allocator)

	skip_token(p, .Struct) or_return
	struct_ast.identifier = parse_token(p, .Identifier) or_return
	skip_token(p, .OpenBrace) or_return
	skip_newlines_mode: Skip_Newlines_Mode = .Zero_Or_More
	for !is_token(p, .CloseBrace) {
		skip_newlines(p, skip_newlines_mode)
		skip_newlines_mode = .One_Or_More
		append(&struct_ast.attributes, parse_attribute(p) or_return)
	}
	skip_token(p, .CloseBrace) or_return
	return struct_ast, nil
}

Attribute :: struct {
	identifier: ^lexing.Token,
	type:       ^Type,
}

@(require_results)
parse_attribute :: proc(p: ^Parser) -> (attribute: ^Attribute, err: Error) {
	attribute = new(Attribute, p.arena_allocator)
	attribute.identifier = parse_token(p, .Identifier) or_return
	attribute.type = parse_type(p) or_return
	return attribute, nil
}
