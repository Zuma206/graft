package lexing

Lexer :: struct {
	using location: Location,
	source:         string,
	tokens:         [dynamic]Token,
	errors:         [dynamic]Error,
	current_error:  union {
		struct {
			location: Location,
			length:   int,
		},
	},
}

@(require_results)
lexer_make :: proc(source: string) -> ^Lexer {
	lexer := new(Lexer)
	lexer^ = {
		tokens         = make([dynamic]Token),
		errors         = make([dynamic]Error),
		line_character = 1,
		source_offset  = 0,
		line_number    = 1,
		source         = source,
	}
	return lexer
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

Error :: struct {
	using location: Location,
	source:         string,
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
	consume_error(lexer)
	append(
		&lexer.tokens,
		{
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

consume_error :: proc(lexer: ^Lexer) -> bool {
	current_error, ok := lexer.current_error.?
	if !ok do return false
	start := lexer.source_offset - current_error.length
	end := start + current_error.length
	append(&lexer.errors, {location = current_error.location, source = lexer.source[start:end]})
	lexer.current_error = nil
	return true
}

peek_string :: proc(lexer: ^Lexer, length: int) -> (string, bool) {
	if ((lexer.source_offset + length) > len(lexer.source)) || length <= 0 do return "", false
	return lexer.source[lexer.source_offset:lexer.source_offset + length], true
}

skip_as_error :: proc(lexer: ^Lexer) -> bool {
	current_error := lexer.current_error.? or_else {location = lexer.location, length = 0}
	current_error.length += 1
	if !skip(lexer) do return false
	lexer.current_error = current_error
	return true
}

Result :: struct {
	tokens: [dynamic]Token,
	errors: [dynamic]Error,
}

destroy :: proc(result: Result) {
	delete(result.errors)
	delete(result.tokens)
}

finish :: proc(lexer: ^Lexer) -> Result {
	consume_error(lexer)
	free(lexer)
	return {tokens = lexer.tokens, errors = lexer.errors}
}
