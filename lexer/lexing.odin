package lexer

lex_token :: proc(lexer: ^Lexer, next: rune) -> bool {
	switch next {
	case '\t', ' ', '\r':
		return skip(lexer)
	case '{':
		return consume(lexer, .OpenBrace)
	case '}':
		return consume(lexer, .CloseBrace)
	case '\n':
		return consume(lexer, .Newline)
	}
	return false
}
