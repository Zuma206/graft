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
