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
	source_offset: int,
	line_number:   int,
	line_offset:   int,
}
