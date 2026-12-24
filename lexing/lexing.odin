package lexing


@(require_results)
lex :: proc(source: string) -> Result {
	lexer := lexer_make(source)
	for next, ok := peek(lexer); ok; next, ok = peek(lexer) {
		if !lex_token(lexer, next) do skip_as_error(lexer)
	}
	return finish(lexer)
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
	case 'a' ..= 'z', 'A' ..= 'Z':
		return consume_word(lexer)
	}
	return false
}

consume_word :: proc(lexer: ^Lexer) -> bool {
	length := 1
	next, ok := peek(lexer, length)
	hit_end := false
	for ; !hit_end && ok; next, ok = peek(lexer, length) {
		switch next {
		case 'a' ..= 'z', 'A' ..= 'Z', '0' ..= '9', '_':
			length += 1
		case:
			hit_end = true
		}
	}
	word := peek_string(lexer, length) or_return
	return consume(lexer, get_word_kind(word), length)
}

get_word_kind :: proc(word: string) -> Kind {
	switch word {
	case "struct":
		return .Struct
	case:
		return .Identifier
	}
}
