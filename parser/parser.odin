package parser

import "../lexer"
import "core:mem"
import vmem "core:mem/virtual"

Parser :: struct {
	tokens: [dynamic]lexer.Token,
	arena:  vmem.Arena,
	offset: int,
}

parser_make :: proc() -> ^Parser {
	parser := new(Parser)
	vmem.arena_init_growing(&parser.arena) or_else panic("failed to allocate AST arena")
	parser.offset = 0
	parser.tokens = nil
	return parser
}

destory :: proc(parser: ^Parser) {
	vmem.arena_destroy(&parser.arena)
	free(parser)
}
