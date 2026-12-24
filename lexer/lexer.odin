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

eof :: proc(lexer: ^Lexer, offset := 0) -> bool {
	return (lexer.source_offset + offset) >= len(lexer.source)
}

peek :: proc(lexer: ^Lexer, offset := 0) -> (rune, bool) {
	if eof(lexer, offset) do return 0, false
	return rune(lexer.source[lexer.source_offset + offset]), true
}

can_skip :: proc(lexer: ^Lexer, length := 1) -> bool {
	return (lexer.source_offset + length) <= len(lexer.source)
}

skip :: proc(lexer: ^Lexer, length := 1) -> bool {
	if !can_skip(lexer, length) do return false
	lexer.line_character += length
	lexer.source_offset += length
	return true
}

consume :: proc(lexer: ^Lexer, kind: Kind, length := 1) -> bool {
	if !can_skip(lexer, length) do return false
	append(
		&lexer.tokens,
		Token {
			source = lexer.source[lexer.source_offset:lexer.source_offset + length],
			location = lexer.location,
			kind = kind,
		},
	)
	assert(skip(lexer, length))
	if kind == .Newline {
		lexer.line_character = 1
		lexer.line_number += 1
	}
	return true
}

peek_string :: proc(lexer: ^Lexer, length: int) -> (string, bool) {
	if ((lexer.source_offset + length) > len(lexer.source)) || length <= 0 do return "", false
	return lexer.source[lexer.source_offset:lexer.source_offset + length], true
}
