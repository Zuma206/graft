package lexer


Lexer :: struct {
	using location: Location,
	source:         string,
	tokens:         [dynamic]Token,
}

Kind :: enum {
	Identifier,
	Struct,
	OpenBrace,
	CloseBrace,
	Newline,
}

Token :: struct {
	using location: Location,
	source:         string,
	kind:           Kind,
}

Location :: struct {
	source_offset:  int,
	line_number:    int,
	line_character: int,
}

eof :: proc(lexer: ^Lexer) -> bool {
	return lexer.source_offset >= len(lexer.source)
}

peek :: proc(lexer: ^Lexer) -> (rune, bool) {
	if eof(lexer) do return 0, false
	return rune(lexer.source[lexer.source_offset]), true
}

can_consume :: proc(lexer: ^Lexer, length := 1) -> bool {
	return (lexer.source_offset + length) <= len(lexer.source)
}

consume :: proc(lexer: ^Lexer, kind: Kind, length := 1) -> bool {
	if !can_consume(lexer, length) do return false
	append(
		&lexer.tokens,
		Token {
			source = lexer.source[lexer.source_offset:lexer.source_offset + length],
			location = lexer.location,
			kind = kind,
		},
	)
	lexer.line_character += length
	lexer.source_offset += length
	if kind == .Newline {
		lexer.line_character = 1
		lexer.line_number += 1
	}
	return true
}
