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
