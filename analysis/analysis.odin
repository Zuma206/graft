package analysis

import "core:mem"

State :: struct {
	arena_allocator: mem.Allocator,
	current_scope:   ^Scope,
	errors:          [dynamic]Error,
}

@(require_results)
state_make :: proc(arena_allocator: mem.Allocator) -> State {
	return {
		arena_allocator = arena_allocator,
		current_scope = scope_make(arena_allocator, nil),
		errors = make([dynamic]Error, arena_allocator),
	}
}

error :: proc(state: ^State, err: Error) {
	append(&state.errors, err)
}

Analysis_Result :: struct($T: typeid) {
	analysis: T,
	errors:   []Error,
}

analyze :: proc(
	arena: mem.Allocator,
	analyze: proc(state: ^State, ast: $T) -> $R,
	ast: T,
) -> (
	result: Analysis_Result(R),
) {
	state := state_make(arena)
	result.analysis = analyze(&state, ast)
	result.errors = state.errors
}
