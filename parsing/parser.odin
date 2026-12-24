package parsing

import "../lexing"
import "core:mem"
import vmem "core:mem/virtual"

Parser :: struct {
	tokens:    [dynamic]lexing.Token,
	allocator: mem.Allocator,
	arena:     vmem.Arena,
	offset:    int,
}

parser_make :: proc() -> ^Parser {
	parser := new(Parser)
	assert(vmem.arena_init_growing(&parser.arena) == nil, "failed to allocate AST arena")
	parser.allocator = vmem.arena_allocator(&parser.arena)
	parser.offset = 0
	parser.tokens = nil
	return parser
}

destory :: proc(parser: ^Parser) {
	vmem.arena_destroy(&parser.arena)
	free(parser)
}

done :: proc(parser: ^Parser) -> bool {
	return parser.offset >= len(parser.tokens)
}

peek :: proc(parser: ^Parser) -> (^lexing.Token, bool) {
	if !done(parser) do return nil, false
	return &parser.tokens[parser.offset], true
}

consume :: proc(parser: ^Parser) -> (^lexing.Token, bool) {
	token, ok := peek(parser)
	if !ok do return nil, false
	parser.offset += 1
	return token, ok
}

skip :: proc(parser: ^Parser) -> bool {
	_, ok := consume(parser)
	return ok
}

Unexpected_EOF_Error :: struct {
	expected: lexing.Kind,
}

Unexpected_Token_Error :: struct {
	expected: lexing.Kind,
	got:      ^lexing.Token,
}


Required :: enum {
	Required,
	Optional,
}

@(require_results)
parse_token :: proc(
	parser: ^Parser,
	kind: lexing.Kind,
	required: Required = .Required,
	store: ^^lexing.Token = nil,
) -> Error {
	token, ok := peek(parser)
	if !ok do return required == .Required ? Unexpected_EOF_Error{expected = kind} : nil
	if token.kind != kind do return required == .Required ? Unexpected_Token_Error{expected = kind, got = token} : nil
	if store != nil do store^ = token
	assert(skip(parser))
	return nil
}

new_ast :: proc {
	new_ast_store,
	new_ast_type,
}

@(require_results)
new_ast_store :: proc(p: ^Parser, store: ^^$T) -> ^T {
	ptr := new_ast_type(p, T)
	if store != nil do store^ = ptr
	return ptr
}

@(require_results)
new_ast_type :: proc(p: ^Parser, $T: typeid) -> ^T {
	return new(T, p.allocator)
}

is_token :: proc(p: ^Parser, kind: lexing.Kind) -> bool {
	token, ok := peek(p)
	return token.kind == kind
}

@(require_results)
parse :: proc(
	p: ^Parser,
	tokens: [dynamic]lexing.Token,
	parse: proc(p: ^Parser, store: ^^$T) -> Error = parse_struct,
) -> (
	^T,
	Error,
) {
	p.tokens = tokens
	p.offset = 0
	result := new_ast(p, T)
	if err := parse(p, &result); err != nil {
		return nil, err
	}
	return result, nil
}
