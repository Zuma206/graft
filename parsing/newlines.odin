package parsing
import "core:log"

Skip_Newlines_Mode :: enum {
	One_Or_More,
	Zero_Or_More,
}

skip_newlines :: proc(p: ^Parser, mode: Skip_Newlines_Mode) -> Error {
	if mode == .One_Or_More do skip_token(p, .Newline) or_return
	for is_token(p, .Newline) do skip_token(p, .Newline) or_return
	return nil
}
