package parsing

import "../lexing"

Type :: lexing.Token

@(require_results)
parse_type :: proc(parser: ^Parser, store: ^^Type) -> Error {
	parse_token(parser, .Identifier, .Required, store) or_return
	return nil
}
