package parsing
import "core:log"

parse_newlines :: proc(p: ^Parser, at_least_one: Required = .Required) -> Error {
	if at_least_one == .Required do parse_token(p, .Newline) or_return
	for is_token(p, .Newline) {
		parse_token(p, .Newline) or_return
	}
	return nil
}
