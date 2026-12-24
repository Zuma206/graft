package parser

import "../lexer"
import vmem "core:mem/virtual"

Parser :: struct {
	tokens: [dynamic]lexer.Token,
	arena:  vmem.Arena,
	offset: int,
}

parser_make :: proc() -> ^Parser {
	parser := new(Parser)
	assert(vmem.arena_init_growing(&parser.arena) == nil, "failed to allocate AST arena")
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

peek :: proc(parser: ^Parser) -> (^lexer.Token, bool) {
	if !done(parser) do return nil, false
	return &parser.tokens[parser.offset], true
}

consume :: proc(parser: ^Parser) -> (^lexer.Token, bool) {
	token, ok := peek(parser)
	if !ok do return nil, false
	parser.offset += 1
	return token, ok
}

skip :: proc(parser: ^Parser) -> bool {
	_, ok := consume(parser)
	return ok
}

Unexpected_EOF_Error :: struct {}

Unexpected_Token_Error :: struct {
	expected: lexer.Kind,
	got:      ^lexer.Token,
}

Parser_Error :: union {
	Unexpected_EOF_Error,
	Unexpected_Token_Error,
}

Required :: enum {
	Required,
	Optional,
}

token :: proc(
	parser: ^Parser,
	kind: lexer.Kind,
	required: Required = .Required,
	store: ^^lexer.Token = nil,
) -> Parser_Error {
	token, ok := peek(parser)
	if !ok do return required == .Required ? Unexpected_EOF_Error{} : nil
	if token.kind != kind do return required == .Required ? Unexpected_Token_Error{expected = kind, got = token} : nil
	if store != nil do store^ = token
	assert(skip(parser))
	return nil
}
