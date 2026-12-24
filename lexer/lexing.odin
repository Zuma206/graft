package lexer

@(require_results)
lex :: proc(source: string) -> ([dynamic]Token, bool) {
	lexer := &Lexer {
		tokens = make([dynamic]Token),
		line_character = 1,
		source_offset = 0,
		line_number = 1,
		source = source,
	}
	for next, ok := peek(lexer); ok; next, ok = peek(lexer) {
		if ok := lex_token(lexer, next); !ok {
			delete(lexer.tokens)
			return nil, false
		}
	}
	return lexer.tokens, true
}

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
