package parsing

import "../lexing"

Type :: lexing.Token

@(require_results)
parse_type :: proc(parser: ^Parser) -> (^Type, Error) {
	return parse_token(parser, .Identifier)
}
